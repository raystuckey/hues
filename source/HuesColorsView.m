//
//  HuesColorsView.m
//  Hues
//
//  Copyright (c) 2014 Zach Waugh
//
//  Permission is hereby granted, free of charge, to any person obtaining a copy
//  of this software and associated documentation files (the "Software"), to deal
//  in the Software without restriction, including without limitation the rights
//  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
//  copies of the Software, and to permit persons to whom the Software is
//  furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in
//  all copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
//  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
//  THE SOFTWARE.

#import "HuesColorsView.h"
#import "NSColor+Extras.h"

#define BORDER_GRAY_VALUE 202
#define BORDER_DARK_GRAY_VALUE 82
#define BORDER_INSET 20
#define TOP_SEPARATOR_OFFSET 130
#define BOTTOM_SEPARATOR_OFFSET 68
#define TOP_GAP 15

@implementation HuesColorsView

- (void)awakeFromNib {
    [super awakeFromNib];
    // The text fields in the xib default to a fixed control background color,
    // which is a touch darker than the window's actual background in dark mode.
    // Make them transparent so they show the window's own background, matching
    // the rest of the panel in both light and dark mode.
    for (NSView *subview in self.subviews) {
        if ([subview isKindOfClass:[NSTextField class]]) {
            [(NSTextField *)subview setBackgroundColor:[NSColor clearColor]];
        } else if ([subview isKindOfClass:[NSButton class]]) {
            // Show the standard macOS copy symbol (two overlapping pages) instead
            // of the word "Copy", matching the icon used by the system elsewhere.
            NSButton *button = (NSButton *)subview;
            button.image = [self copySymbolImage];
            button.title = @"";
            button.imagePosition = NSImageOnly;
            // Use the new Liquid Glass bezel style so the button matches the
            // glass treatment used by the system elsewhere. It only exists on
            // macOS 26+, so on older systems the button keeps the default bezel.
            if (@available(macOS 26.0, *)) {
                button.bezelStyle = NSBezelStyleGlass;
            }
        }
    }
}

// Returns the copy symbol pre-drawn in the same color the value text uses.
// On recent macOS versions NSButton draws symbol images in the accent color
// (ignoring the template flag and contentTintColor), so bake the color into
// the bitmap ourselves to guarantee the icon matches the text next to it.
- (NSImage *)copySymbolImage {
    NSImage *symbol = [NSImage imageWithSystemSymbolName:@"doc.on.doc"
                                   accessibilityDescription:@"Copy"];
    if (!symbol) {
        return nil;
    }

    NSImage *tinted = [[NSImage alloc] initWithSize:[symbol size]];
    [tinted lockFocus];
    NSRect rect = NSMakeRect(0, 0, [symbol size].width, [symbol size].height);
    [symbol drawInRect:rect fromRect:NSZeroRect operation:NSCompositingOperationSourceOver fraction:1.0];
    [[self valueTextColor] set];
    NSRectFillUsingOperation(rect, NSCompositingOperationSourceAtop);
    [tinted unlockFocus];
    return tinted;
}

// The color the hex/RGB/HSL text is drawn in: pure black in light mode,
// pure white in dark mode (see HuesWindowController), resolved to a concrete
// color here so it can be baked into the icon bitmap.
- (NSColor *)valueTextColor {
    NSAppearanceName match = [self.effectiveAppearance bestMatchFromAppearancesWithNames:@[NSAppearanceNameDarkAqua, NSAppearanceNameAqua]];
    return (match == NSAppearanceNameDarkAqua) ? [NSColor whiteColor] : [NSColor blackColor];
}

- (void)viewDidChangeEffectiveAppearance {
    [super viewDidChangeEffectiveAppearance];
    // The icon colors are baked into bitmaps, so rebuild the copy icons and
    // the box and separator colors when the user switches between light and
    // dark mode.
    for (NSView *subview in self.subviews) {
        if ([subview isKindOfClass:[NSButton class]]) {
            NSButton *button = (NSButton *)subview;
            if (button.image) {
                button.image = [self copySymbolImage];
            }
            [button setNeedsDisplay:YES];
        }
    }
    self.needsDisplay = YES;
}

- (void)drawRect:(NSRect)dirtyRect {
    NSRect bounds = self.bounds;
    
    // This view draws no background of its own. Leaving it transparent lets the
    // color panel's own window background show through, so this section matches
    // the rest of the window exactly in both light and dark mode. (Filling with a
    // fixed semantic color such as windowBackgroundColor came out slightly off —
    // a touch darker than the window's actual background in dark mode.)
    
    // A subtle 1px border and separators: a slightly darker line in light mode,
    // a slightly lighter line in dark mode.
    NSColor *borderColor = [NSColor hues_dynamicColorWithLight:[NSColor colorWithWhite:BORDER_GRAY_VALUE / 255.0 alpha:1.0] dark:[NSColor colorWithWhite:BORDER_DARK_GRAY_VALUE / 255.0 alpha:1.0]];
    [borderColor set];
    // Top border
    NSRectFill(NSMakeRect(0, bounds.size.height - TOP_GAP - 1, bounds.size.width, 1));
    
    // Separator lines - this is a crappy way to do this, but currently the view doesn't resize vertically
    NSRectFill(NSMakeRect(BORDER_INSET, TOP_SEPARATOR_OFFSET, bounds.size.width - (BORDER_INSET * 2), 1));
    NSRectFill(NSMakeRect(BORDER_INSET, BOTTOM_SEPARATOR_OFFSET, bounds.size.width - (BORDER_INSET * 2), 1));
}

@end
