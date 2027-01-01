// Finds how wide pictures are, on another thread and slowly, for the examples of slow checks.
#import <Foundation/Foundation.h>
#import <ImageIO/ImageIO.h>
#include <stdint.h>
#include <string.h>
#include <unistd.h>

static NSObject *lock;
static uint64_t wanted;
static NSData *answer;

static uint32_t width_of(NSString *path) {
    CGImageSourceRef source = CGImageSourceCreateWithURL((__bridge CFURLRef)[NSURL fileURLWithPath:path], NULL);
    if (!source) return 0;
    NSDictionary *about = CFBridgingRelease(CGImageSourceCopyPropertiesAtIndex(source, 0, NULL));
    CFRelease(source);
    return [about[(id)kCGImagePropertyPixelWidth] unsignedIntValue];
}

// Each path is followed by a zero. A new call makes the one before it count for nothing.
void blood_dropzone_measure(uint64_t ticket, const uint8_t *bytes, size_t size) {
    static dispatch_once_t once;
    dispatch_once(&once, ^{ lock = [NSObject new]; });
    NSMutableArray<NSString *> *paths = [NSMutableArray array];
    for (size_t from = 0, i = 0; i < size; i++) {
        if (bytes[i]) continue;
        [paths addObject:[[NSString alloc] initWithBytes:bytes + from length:i - from encoding:NSUTF8StringEncoding] ?: @""];
        from = i + 1;
    }
    @synchronized (lock) { wanted = ticket; answer = nil; }
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        // So that there is something to see.
        usleep(1500000);
        NSMutableData *widths = [NSMutableData data];
        for (NSString *path in paths) @autoreleasepool { uint32_t width = width_of(path); [widths appendBytes:&width length:sizeof width]; }
        @synchronized (lock) { if (wanted == ticket) answer = widths; }
    });
}

// Copies out how wide each picture is, or 0 for what isn't one. Returns 0 if that isn't known yet.
uint32_t blood_dropzone_measured(uint64_t ticket, uint32_t *out, size_t count) {
    @synchronized (lock) {
        if (wanted != ticket || !answer || answer.length != count * sizeof *out) return 0;
        if (count) memcpy(out, answer.bytes, answer.length);
        answer = nil;
        return 1;
    }
}
