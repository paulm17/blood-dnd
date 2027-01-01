// Stands in for mac/desktop.m on systems where this isn't supported.
#include <stddef.h>
#include <stdint.h>

uint64_t blood_dnd_desktop_choose(uint32_t multiple, uint32_t folders, const uint8_t *kinds, size_t size) { (void)multiple; (void)folders; (void)kinds; (void)size; return 0; }
uint64_t blood_dnd_desktop_paste(void) { return 0; }
uint64_t blood_dnd_desktop_mime(const uint8_t *ending, size_t size) { (void)ending; (void)size; return 0; }
void blood_dnd_desktop_found(uint8_t *out, size_t size) { (void)out; (void)size; }
