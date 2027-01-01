// Stands in for mac/pictures.m on other systems, where there are no pictures to drop.
#include <stddef.h>
#include <stdint.h>

uint64_t blood_gallery_choose(void) { return 0; }
void blood_gallery_chosen(uint8_t *out, size_t size) { (void)out; (void)size; }
uint64_t blood_gallery_file_size(const uint8_t *path, size_t size) { (void)path; (void)size; return 0; }
uint32_t blood_gallery_load(const uint8_t *path, size_t size, uint32_t width, uint8_t *out, size_t room) {
    (void)path; (void)size; (void)width; (void)out; (void)room;
    return 0;
}
