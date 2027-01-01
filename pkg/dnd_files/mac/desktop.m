// The window for choosing files, files on the clipboard, and types of files.
#import <AppKit/AppKit.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#include <stdint.h>
#include <string.h>

// Only the main thread uses this: what the last call found, until it is copied out. Each text is followed
// by a zero.
static NSData *found;

static uint64_t keep(NSData *data) { found = data; return data.length; }

static void add_path(NSMutableData *out, NSURL *url) {
    const char *path = url.filePathURL.fileSystemRepresentation;
    if (path) [out appendBytes:path length:strlen(path) + 1];
}

static NSString *mime_of(NSString *ending) {
    return ending.length ? [UTType typeWithFilenameExtension:ending].preferredMIMEType : nil;
}

// Greys out the files that the chosen kind leaves out.
@interface BloodDndChooser : NSObject <NSOpenSavePanelDelegate>
// For each kind, its label and then what a file has to match one of.
@property (nonatomic) NSArray<NSArray<NSString *> *> *kinds;
@property (nonatomic) NSUInteger kind;
@property (nonatomic, weak) NSOpenPanel *panel;
@end

@implementation BloodDndChooser

- (BOOL)panel:(id)sender shouldEnableURL:(NSURL *)url {
    (void)sender;
    NSNumber *folder = nil;
    [url getResourceValue:&folder forKey:NSURLIsDirectoryKey error:nil];
    if (folder.boolValue || self.kind >= self.kinds.count) return YES;
    NSString *name = url.lastPathComponent.lowercaseString, *mime = mime_of(url.pathExtension).lowercaseString ?: @"";
    NSArray<NSString *> *kind = self.kinds[self.kind];
    for (NSUInteger i = 1; i < kind.count; i++) {
        NSString *want = kind[i].lowercaseString;
        if ([want hasPrefix:@"."] ? [name hasSuffix:want]
            : [want hasSuffix:@"/*"] ? [mime hasPrefix:[want substringToIndex:want.length - 1]]
            : [mime isEqualToString:want]) return YES;
    }
    return NO;
}

- (void)pick:(NSPopUpButton *)button {
    self.kind = (NSUInteger)button.indexOfSelectedItem;
    [self.panel validateVisibleColumns];
}

@end

// A list of kinds is a label and what a file has to match, each followed by a zero, with one more zero after
// each kind.
static NSArray<NSArray<NSString *> *> *read_kinds(const uint8_t *bytes, size_t size) {
    NSMutableArray *kinds = [NSMutableArray array];
    NSMutableArray *kind = [NSMutableArray array];
    for (size_t from = 0, i = 0; i < size; i++) {
        if (bytes[i]) continue;
        if (i > from) [kind addObject:[[NSString alloc] initWithBytes:bytes + from length:i - from encoding:NSUTF8StringEncoding] ?: @""];
        else { [kinds addObject:kind]; kind = [NSMutableArray array]; }
        from = i + 1;
    }
    return kinds;
}

// Asks for files, or for folders, and waits for the answer. Returns how many bytes the paths take.
uint64_t blood_dnd_desktop_choose(uint32_t multiple, uint32_t folders, const uint8_t *kinds, size_t size) {
    @autoreleasepool {
        NSOpenPanel *panel = [NSOpenPanel openPanel];
        panel.allowsMultipleSelection = multiple != 0;
        panel.canChooseDirectories = folders != 0;
        panel.canChooseFiles = folders == 0;
        BloodDndChooser *chooser = [BloodDndChooser new];
        chooser.kinds = read_kinds(kinds, size);
        chooser.panel = panel;
        if (!folders && chooser.kinds.count) panel.delegate = chooser;
        if (!folders && chooser.kinds.count > 1) {
            NSPopUpButton *button = [[NSPopUpButton alloc] initWithFrame:NSMakeRect(0, 0, 300, 26) pullsDown:NO];
            // Straight into the menu, as the button drops a title that it already has.
            for (NSArray<NSString *> *kind in chooser.kinds) [button.menu addItemWithTitle:kind.firstObject action:nil keyEquivalent:@""];
            button.target = chooser;
            button.action = @selector(pick:);
            NSView *around = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 320, 46)];
            [button setFrameOrigin:NSMakePoint(10, 10)];
            [around addSubview:button];
            panel.accessoryView = around;
            panel.accessoryViewDisclosed = YES;
        }
        NSMutableData *out = [NSMutableData data];
        if ([panel runModal] == NSModalResponseOK) for (NSURL *url in panel.URLs) add_path(out, url);
        panel.delegate = nil;
        return keep(out);
    }
}

// Files on the clipboard, or else a picture, which is saved to a new folder for temporary files. Returns how
// many bytes the paths take.
uint64_t blood_dnd_desktop_paste(void) {
    @autoreleasepool {
        NSPasteboard *board = NSPasteboard.generalPasteboard;
        NSMutableData *out = [NSMutableData data];
        NSArray<NSURL *> *urls = [board readObjectsForClasses:@[NSURL.class] options:@{NSPasteboardURLReadingFileURLsOnlyKey: @YES}];
        for (NSURL *url in urls) add_path(out, url);
        if (out.length) return keep(out);
        NSData *png = [board dataForType:NSPasteboardTypePNG];
        if (!png) {
            NSData *tiff = [board dataForType:NSPasteboardTypeTIFF];
            if (tiff) png = [[NSBitmapImageRep imageRepWithData:tiff] representationUsingType:NSBitmapImageFileTypePNG properties:@{}];
        }
        if (!png) return keep(out);
        NSString *name = [@"blood-dnd-" stringByAppendingString:NSUUID.UUID.UUIDString];
        NSURL *folder = [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:name] isDirectory:YES];
        NSURL *file = [folder URLByAppendingPathComponent:@"image.png"];
        if ([NSFileManager.defaultManager createDirectoryAtURL:folder withIntermediateDirectories:YES attributes:@{NSFilePosixPermissions: @0700} error:nil]
            && [png writeToURL:file options:NSDataWritingAtomic error:nil]) add_path(out, file);
        return keep(out);
    }
}

// The MIME type for a name's ending, without the dot. Returns how many bytes it takes, or 0.
uint64_t blood_dnd_desktop_mime(const uint8_t *ending, size_t size) {
    @autoreleasepool {
        NSString *text = [[NSString alloc] initWithBytes:ending length:size encoding:NSUTF8StringEncoding];
        return keep([mime_of(text) dataUsingEncoding:NSUTF8StringEncoding] ?: NSData.data);
    }
}

// Copies out what the last call found.
void blood_dnd_desktop_found(uint8_t *out, size_t size) {
    if (found.length && size >= found.length) memcpy(out, found.bytes, found.length);
    found = nil;
}
