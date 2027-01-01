// Chooses and loads pictures, for the File example.
#import <AppKit/AppKit.h>
#import <ImageIO/ImageIO.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#include <math.h>
#include <stdint.h>
#include <string.h>

// Only the main thread uses this: the path of each chosen file, followed by a zero.
static NSData *chosen;

static NSURL *url_of(const uint8_t *path, size_t size) {
    NSString *text = [[NSString alloc] initWithBytes:path length:size encoding:NSUTF8StringEncoding];
    return text ? [NSURL fileURLWithPath:text] : nil;
}

// Asks for pictures, and waits for the answer. Returns how many bytes the paths take.
uint64_t blood_gallery_choose(void) {
    @autoreleasepool {
        NSOpenPanel *panel = [NSOpenPanel openPanel];
        panel.allowsMultipleSelection = YES;
        panel.allowedContentTypes = @[UTTypeImage];
        NSMutableData *out = [NSMutableData data];
        if ([panel runModal] == NSModalResponseOK) {
            for (NSURL *url in panel.URLs) {
                const char *path = url.fileSystemRepresentation;
                [out appendBytes:path length:strlen(path) + 1];
            }
        }
        chosen = out;
        return out.length;
    }
}

void blood_gallery_chosen(uint8_t *out, size_t size) {
    memcpy(out, chosen.bytes, MIN(size, (size_t)chosen.length));
    chosen = nil;
}

// The size of a file in bytes, or 0.
uint64_t blood_gallery_file_size(const uint8_t *path, size_t size) {
    @autoreleasepool {
        NSNumber *bytes = nil;
        [url_of(path, size) getResourceValue:&bytes forKey:NSURLFileSizeKey error:nil];
        return bytes.unsignedLongLongValue;
    }
}

// Fills `out` with the picture, `width` pixels wide, cut so that it covers all of it, on white. Returns 0
// if the file isn't a picture.
uint32_t blood_gallery_load(const uint8_t *path, size_t size, uint32_t width, uint8_t *out, size_t room) {
    @autoreleasepool {
        size_t height = width ? room / 4 / width : 0;
        NSURL *url = url_of(path, size);
        if (!url || !height) return 0;
        CGImageSourceRef source = CGImageSourceCreateWithURL((__bridge CFURLRef)url, NULL);
        if (!source) return 0;
        NSDictionary *about = CFBridgingRelease(CGImageSourceCopyPropertiesAtIndex(source, 0, NULL));
        double w = [about[(id)kCGImagePropertyPixelWidth] doubleValue], h = [about[(id)kCGImagePropertyPixelHeight] doubleValue];
        if (w < 1 || h < 1) { CFRelease(source); return 0; }
        // From 5 on, the picture is on its side.
        if ([about[(id)kCGImagePropertyOrientation] intValue] >= 5) { double t = w; w = h; h = t; }
        double scale = MIN(1.0, MAX(width / w, height / h));
        NSDictionary *how = @{
            (id)kCGImageSourceCreateThumbnailFromImageAlways: @YES,
            (id)kCGImageSourceCreateThumbnailWithTransform: @YES,
            (id)kCGImageSourceThumbnailMaxPixelSize: @(ceil(MAX(w, h) * scale)),
        };
        CGImageRef image = CGImageSourceCreateThumbnailAtIndex(source, 0, (__bridge CFDictionaryRef)how);
        CFRelease(source);
        if (!image) return 0;
        CGColorSpaceRef space = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
        CGContextRef to = CGBitmapContextCreate(out, width, height, 8, width * 4, space, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
        CGColorSpaceRelease(space);
        if (to) {
            CGContextSetRGBFillColor(to, 1, 1, 1, 1);
            CGContextFillRect(to, CGRectMake(0, 0, width, height));
            CGContextSetInterpolationQuality(to, kCGInterpolationHigh);
            double iw = CGImageGetWidth(image), ih = CGImageGetHeight(image), fit = MAX(width / iw, height / ih);
            CGContextDrawImage(to, CGRectMake((width - iw * fit) / 2, (height - ih * fit) / 2, iw * fit, ih * fit), image);
            CGContextRelease(to);
        }
        CGImageRelease(image);
        return to ? 1 : 0;
    }
}
