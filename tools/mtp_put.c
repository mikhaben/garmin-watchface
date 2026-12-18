#include <libmtp.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <sys/stat.h>

static uint32_t find_child(LIBMTP_mtpdevice_t *device, uint32_t storage, uint32_t parent, const char *name, int want_folder) {
    uint32_t found = 0;
    LIBMTP_file_t *file = LIBMTP_Get_Files_And_Folders(device, storage, parent);
    while (file != NULL) {
        LIBMTP_file_t *next = file->next;
        int is_folder = file->filetype == LIBMTP_FILETYPE_FOLDER;
        if (found == 0 && is_folder == want_folder && strcasecmp(file->filename, name) == 0) {
            found = file->item_id;
        }
        LIBMTP_destroy_file_t(file);
        file = next;
    }
    return found;
}

static uint32_t find_folder(LIBMTP_mtpdevice_t *device, uint32_t storage, const char *path) {
    char *copy = strdup(path);
    uint32_t parent = LIBMTP_FILES_AND_FOLDERS_ROOT;
    for (char *part = strtok(copy, "/"); part != NULL; part = strtok(NULL, "/")) {
        parent = find_child(device, storage, parent, part, 1);
        if (parent == 0) {
            break;
        }
    }
    free(copy);
    return parent;
}

int main(int argc, char **argv) {
    if (argc != 4) {
        fprintf(stderr, "usage: mtp-put <local file> <folder path, e.g. GARMIN/Apps> <remote name>\n");
        return 2;
    }
    const char *local = argv[1];
    const char *folder_path = argv[2];
    const char *remote_name = argv[3];

    struct stat info;
    if (stat(local, &info) != 0) {
        fprintf(stderr, "mtp-put: cannot read %s\n", local);
        return 1;
    }

    LIBMTP_Init();
    LIBMTP_raw_device_t *raw_devices = NULL;
    int raw_count = 0;
    LIBMTP_mtpdevice_t *device = NULL;
    if (LIBMTP_Detect_Raw_Devices(&raw_devices, &raw_count) == LIBMTP_ERROR_NONE && raw_count > 0) {
        device = LIBMTP_Open_Raw_Device_Uncached(&raw_devices[0]);
    }
    free(raw_devices);
    if (device == NULL) {
        fprintf(stderr, "mtp-put: no MTP device found; plug the watch in and quit Garmin Express\n");
        return 1;
    }
    if (LIBMTP_Get_Storage(device, LIBMTP_STORAGE_SORTBY_NOTSORTED) != 0 || device->storage == NULL) {
        fprintf(stderr, "mtp-put: the device reports no storage\n");
        LIBMTP_Release_Device(device);
        return 1;
    }

    int status = 1;
    int folder_found = 0;
    for (LIBMTP_devicestorage_t *storage = device->storage; storage != NULL; storage = storage->next) {
        uint32_t folder = find_folder(device, storage->id, folder_path);
        if (folder == 0) {
            continue;
        }
        folder_found = 1;
        uint32_t existing = find_child(device, storage->id, folder, remote_name, 0);
        if (existing != 0 && LIBMTP_Delete_Object(device, existing) != 0) {
            fprintf(stderr, "mtp-put: could not replace existing %s/%s\n", folder_path, remote_name);
            LIBMTP_Dump_Errorstack(device);
            break;
        }
        LIBMTP_file_t *file = LIBMTP_new_file_t();
        file->filename = strdup(remote_name);
        file->filesize = (uint64_t)info.st_size;
        file->filetype = LIBMTP_FILETYPE_UNKNOWN;
        file->parent_id = folder;
        file->storage_id = storage->id;
        if (LIBMTP_Send_File_From_File(device, local, file, NULL, NULL) == 0) {
            printf("mtp-put: sent %s to %s/%s (%lld bytes)\n", local, folder_path, remote_name, (long long)info.st_size);
            status = 0;
        } else {
            fprintf(stderr, "mtp-put: sending %s failed\n", local);
            LIBMTP_Dump_Errorstack(device);
        }
        LIBMTP_destroy_file_t(file);
        break;
    }
    if (!folder_found) {
        fprintf(stderr, "mtp-put: folder %s not found on the device\n", folder_path);
    }
    LIBMTP_Release_Device(device);
    return status;
}
