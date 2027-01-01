// Stands in for mac/measure.m on other systems: nothing is a picture.
#include <stddef.h>
#include <stdint.h>
#include <string.h>

void blood_dropzone_measure(uint64_t ticket, const uint8_t *bytes, size_t size) { (void)ticket; (void)bytes; (void)size; }
uint32_t blood_dropzone_measured(uint64_t ticket, uint32_t *out, size_t count) { (void)ticket; memset(out, 0, count * sizeof *out); return 1; }
