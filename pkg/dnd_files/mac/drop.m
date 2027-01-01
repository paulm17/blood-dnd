// Files dragged over the window from Finder and other apps.
//
// It relies on parts of Blood that aren't public (`blood_ui_post_event`, and the view that has a
// `shellHandle`), so try a real drop after every Blood update. Once Blood delivers dropped files
// itself, that can replace this file.
//
// Adapted from two projects, and changed from both. Their licenses are at the end of this file.
// - UniDragAndDropForMac: laying a view over a window that something else made.
// - GLFW 3.6, cocoa_window.m: reading the files and where they were dropped.
// Changes: the view registers itself when made from code, resizes with the window and lets clicks
// through; only files are accepted, and only where the app wants them; and what happens is kept
// until the app's loop asks for it.
#import <AppKit/AppKit.h>
#include <math.h>
#include <stdint.h>
#include <string.h>

// From Blood's `ui`. Kind 3 is a mouse move, in sixteenths of a point.
extern uint64_t blood_ui_post_event(uint64_t host, uint64_t kind, uint64_t mods, int64_t a, int64_t b);

enum { NOTHING = 0, OVER = 1, LEFT = 2, DROPPED = 3 };

// Only the main thread uses these.
static uint32_t news = NOTHING;
static NSPoint place;
static NSData *paths;
static BOOL wanted = NO;

@interface BloodDndDropView : NSView
// Blood's own view, and its handle for the window.
@property (nonatomic, weak) NSView *face;
@property (nonatomic) uint64_t host;
@end

// The path of each file, followed by a zero.
static NSData *read_paths(id<NSDraggingInfo> sender) {
    NSMutableData *out = [NSMutableData data];
    NSArray<NSURL *> *urls = [sender.draggingPasteboard readObjectsForClasses:@[NSURL.class]
                                                                     options:@{NSPasteboardURLReadingFileURLsOnlyKey: @YES}];
    for (NSURL *url in urls) {
        const char *path = url.filePathURL.fileSystemRepresentation;
        if (path) [out appendBytes:path length:strlen(path) + 1];
    }
    return out;
}

@implementation BloodDndDropView

- (instancetype)initWithFrame:(NSRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
        [self registerForDraggedTypes:@[NSPasteboardTypeFileURL]];
    }
    return self;
}

- (NSView *)hitTest:(NSPoint)point { (void)point; return nil; }

// The mouse move wakes the app's loop. macOS sends none of its own during a drag.
- (void)tell:(uint32_t)what {
    // A drop that hasn't been read yet mustn't be lost to a new drag.
    if (news == DROPPED) return;
    news = what;
    // Once the files have left, nothing in the window is under the mouse.
    NSPoint at = what == LEFT ? NSMakePoint(-1, -1) : place;
    blood_ui_post_event(self.host, 3, 0, lround(at.x * 16.0), lround(at.y * 16.0));
}

- (NSDragOperation)draggingEntered:(id<NSDraggingInfo>)sender {
    if (news != DROPPED) paths = read_paths(sender);
    wanted = NO;
    return [self draggingUpdated:sender];
}

- (NSDragOperation)draggingUpdated:(id<NSDraggingInfo>)sender {
    if (news != DROPPED) place = [self.face convertPoint:sender.draggingLocation fromView:nil];
    [self tell:OVER];
    if (!wanted) return NSDragOperationNone;
    NSDragOperation allowed = sender.draggingSourceOperationMask;
    return allowed & NSDragOperationCopy ? NSDragOperationCopy : allowed & NSDragOperationGeneric;
}

- (void)draggingExited:(id<NSDraggingInfo>)sender { (void)sender; [self tell:LEFT]; }

- (BOOL)performDragOperation:(id<NSDraggingInfo>)sender {
    if (news == DROPPED) return NO;
    place = [self.face convertPoint:sender.draggingLocation fromView:nil];
    [self tell:DROPPED];
    return YES;
}

@end

// Makes Blood's windows accept files, unless they already do.
static void attach(void) {
    for (NSWindow *window in NSApp.windows) {
        NSView *root = window.contentView;
        NSView *face = nil;
        BOOL done = NO;
        for (NSView *view in root.subviews) {
            if ([view isKindOfClass:BloodDndDropView.class]) done = YES;
            if (!face && [view respondsToSelector:NSSelectorFromString(@"shellHandle")]) face = view;
        }
        if (done || !face) continue;
        BloodDndDropView *over = [[BloodDndDropView alloc] initWithFrame:root.bounds];
        over.face = face;
        over.host = [[face valueForKey:@"shellHandle"] unsignedLongLongValue];
        [root addSubview:over];
    }
}

// What has happened since the last call. `accept` is whether a drop is wanted where the files are now.
uint32_t blood_dnd_drop_news(uint32_t accept) {
    attach();
    wanted = accept != 0;
    uint32_t out = news;
    news = NOTHING;
    return out;
}

double blood_dnd_drop_x(void) { return place.x; }
double blood_dnd_drop_y(void) { return place.y; }

uint64_t blood_dnd_drop_size(void) { return paths.length; }

// Copies out the paths, each followed by a zero.
void blood_dnd_drop_paths(uint8_t *out, size_t size) {
    if (size >= paths.length && paths.length > 0) memcpy(out, paths.bytes, paths.length);
}

/*
UniDragAndDropForMac, https://github.com/baobao/UniDragAndDropForMac

MIT License

Copyright (c) 2020 Shunsuke Ohba

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

GLFW, https://github.com/glfw/glfw

Copyright (c) 2009-2019 Camilla Löwy <elmindreda@glfw.org>

This software is provided 'as-is', without any express or implied
warranty. In no event will the authors be held liable for any damages
arising from the use of this software.

Permission is granted to anyone to use this software for any purpose,
including commercial applications, and to alter it and redistribute it
freely, subject to the following restrictions:

1. The origin of this software must not be misrepresented; you must not
   claim that you wrote the original software. If you use this software
   in a product, an acknowledgment in the product documentation would
   be appreciated but is not required.

2. Altered source versions must be plainly marked as such, and must not
   be misrepresented as being the original software.

3. This notice may not be removed or altered from any source
   distribution.

*/
