// Stands in for mac/drop.m on systems where dropping files isn't supported.
#include <stddef.h>
#include <stdint.h>

uint32_t blood_dnd_drop_news(uint32_t accept) { (void)accept; return 0; }
double blood_dnd_drop_x(void) { return 0; }
double blood_dnd_drop_y(void) { return 0; }
uint64_t blood_dnd_drop_size(void) { return 0; }
void blood_dnd_drop_paths(uint8_t *out, size_t size) { (void)out; (void)size; }
