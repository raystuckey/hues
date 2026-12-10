//
//  HuesMainController.m
//  Hues
//
//  Copyright (c) 2014 Zach Waugh
//
//  Permission is hereby granted, free of charge, to any person obtaining a copy
//  of this software and associated documentation files (the "Software"), to deal
//  in the Software without restriction, including without limitation the rights
//  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
//  copies of the Software, and to permit persons with whom the Software is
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
//  OUT OF OR IN CONNECTION WITH THE SOFTWARE FOR THE USE OR OTHER DEALINGS IN
//  THE SOFTWARE.

// NSColorPanelWheelModeMask            - Color Wheel
// NSColorPanelGrayModeMask             - Color Sliders
// NSColorPanelRGBModeMask              - Color Sliders
// NSColorPanelCMYKModeMask             - Color Sliders
// NSColorPanelHSBModeMask              - Color Sliders
// NSColorPanelColorListModeMask        - Color Palettes
// NSColorPanelCustomPaletteModeMask    - Image Palettes
// NSColorPanelCrayonModeMask           - Crayons
// NSColorPanelAllModesMask             - All

#import "HuesWindowController.h"
#import "HuesColorsView.h"
#import "HuesPreferences.h"
#import "HuesHistoryManager.h"
#import "HuesGlobal.h"
#import "NSColor+Extras.h"

@interface HuesWindowController ()

- (void)copyToClipboard:(NSString *)value;
- (void)updateLabelsWithColor:(NSColor *)color;
- (BOOL)hues_frameIsOnScreen:(NSRect)frame;
- (NSSplitView *)hues_colorAreaSplitView;

@end

@implementation HuesWindowController

static NSString *const kHuesFrameAutosaveName = @"HuesColorPanel";

- (id)init {
    self = [super init];
    if (!self) return nil;
    
    self.colorPanel = [NSColorPanel sharedColorPanel];
    [self.colorPanel setStyleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable];
    [self.colorPanel setTitle:@"Hues"];
    // Use the expanded toolbar layout so the five color-mode buttons (Wheel, Sliders,
    // Palette, Image Palettes, Crayons) all show in a row, instead of collapsing into
    // an overflow (>>) menu when the accessory view below is present.
    if (@available(macOS 11.0, *)) {
        [self.colorPanel setToolbarStyle:NSWindowToolbarStyleExpanded];
    }
    [self.colorPanel setDelegate:self];
    [self.colorPanel setShowsAlpha:YES];
    [self.colorPanel setFloatingPanel:NO];
    [self.colorPanel setHidesOnDeactivate:NO];
    [self.colorPanel setShowsAlpha:YES];
    [self.colorPanel setTarget:self];
    [self.colorPanel setAction:@selector(colorChanged:)];
    [self.colorPanel setMaxSize:NSMakeSize(FLT_MAX, FLT_MAX)];
    // The panel is recreated on every launch (with the accessory view), so there
    // is no point in letting AppKit snapshot and restore its window state; opting
    // out also keeps crash-recovery prompts away from this utility window.
    [self.colorPanel setRestorable:NO];
    
    [NSBundle.mainBundle loadNibNamed:@"HuesColorsView" owner:self topLevelObjects:nil];
    [self updateLabelsWithColor:[self.colorPanel color]];
    [self.colorPanel setAccessoryView:self.colorsView];
    
    // The shared color panel's internal split view autosaves its divider layout
    // under its own preferences key. Stale values — for example from older
    // builds, or from the user having used the system color panel — can make
    // the color area taller than the window can fit, which is why Hues used to
    // open at maximum height every time. Stop the split view autosaving; the
    // layout is re-derived from the window's size instead.
    [[self hues_colorAreaSplitView] setAutosaveName:@""];
    
    // Remember the window's size and position across launches, and open where it
    // was last closed. On first launch (nothing saved yet), or if the saved frame
    // ended up off-screen, center the window instead.
    BOOL hasSavedFrame = [NSUserDefaults.standardUserDefaults objectForKey:[@"NSWindow Frame " stringByAppendingString:kHuesFrameAutosaveName]] != nil;
    if (hasSavedFrame) {
        // setFrameAutosaveName: restores the saved frame immediately. However,
        // the panel's internal layout reflow that runs during that restore can
        // grow the window by about 100 points (its internal alpha-bar row gets
        // re-derived and the window is resized to fit it). Re-assert the saved
        // frame afterwards with a plain setFrame:, which is authoritative and
        // sticks, so the window opens exactly where it was last closed. If the
        // saved frame is smaller than the panel's minimum size, AppKit clamps
        // it; if it is off-screen, the check below re-centers it.
        [self.colorPanel setFrameAutosaveName:kHuesFrameAutosaveName];
        NSString *frameString = [NSUserDefaults.standardUserDefaults objectForKey:[@"NSWindow Frame " stringByAppendingString:kHuesFrameAutosaveName]];
        NSArray *components = [frameString componentsSeparatedByString:@" "];
        if ([components count] >= 4) {
            NSRect savedFrame = NSMakeRect([components[0] doubleValue], [components[1] doubleValue], [components[2] doubleValue], [components[3] doubleValue]);
            [self.colorPanel setFrame:savedFrame display:NO];
        }
    }
    [self.colorPanel makeKeyAndOrderFront:nil];
    
    // The panel only reaches its final size once it is displayed, so the frame
    // must be checked on the next run loop pass, after display has settled.
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        if (!weakSelf) return;
        if (hasSavedFrame) {
            if (![weakSelf hues_frameIsOnScreen:weakSelf.colorPanel.frame]) {
                [weakSelf.colorPanel center];
            }
        } else {
            // First launch: the panel's natural height plus the accessory view is
            // taller than most screens, which makes the window open maximized and
            // get clipped. Cap the height so the window is fully visible, then
            // center it. From now on the saved frame (above) decides the size.
            NSRect frame = weakSelf.colorPanel.frame;
            NSScreen *screen = weakSelf.colorPanel.screen ?: [NSScreen.screens firstObject];
            CGFloat maxHeight = screen.frame.size.height - 40;
            if (frame.size.height > maxHeight) {
                frame.origin.y = 0;
                frame.size.height = maxHeight;
                [weakSelf.colorPanel setFrame:frame display:YES];
            }
            [weakSelf.colorPanel center];
        }
    });
    
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(updateColor:) name:HuesUpdateColorNotification object:nil];
    
    return self;
}

- (void)dealloc
{
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)colorChanged:(id)sender {
    NSColor *color = [sender color];
    [HuesHistoryManager.sharedManager addColor:color];
    
    if (HuesPreferences.copyToClipboard) {
        if ([HuesPreferences defaultRepresentation] == HuesHexRepresentation) {
            [self copyToClipboard:[color hues_hex]];
        } else if ([HuesPreferences defaultRepresentation] == HuesRGBRepresentation) {
            [self copyToClipboard:[color hues_rgb]];
        } else if ([HuesPreferences defaultRepresentation] == HuesHSLRepresentation) {
            [self copyToClipboard:[color hues_hsb]];
        }
    }
    
    [self updateLabelsWithColor:color];
}

- (void)updateColor:(NSNotification *)notification {
    NSColor *color = [notification object];
    [self.colorPanel setColor:color];
    [self updateLabelsWithColor:color];
}

- (void)updateLabelsWithColor:(NSColor *)color {
    // Setup overlay text attributes
    NSShadow *shadow = [[NSShadow alloc] init];
    [shadow setShadowColor:[NSColor hues_dynamicColorWithLight:[NSColor colorWithCalibratedWhite:1.0 alpha:0.5] dark:[NSColor colorWithCalibratedWhite:0.0 alpha:0.5]]];
    [shadow setShadowOffset:NSMakeSize(0, -1)];
    // White text with a dark shadow in dark mode, black text with a light shadow in light mode.
    NSDictionary *attributes = [NSDictionary dictionaryWithObjectsAndKeys:shadow, NSShadowAttributeName, [NSFont systemFontOfSize:14.0 weight:NSFontWeightMedium], NSFontAttributeName, [NSColor hues_dynamicColorWithLight:[NSColor colorWithWhite:0.0 alpha:1.0] dark:[NSColor colorWithWhite:1.0 alpha:1.0]], NSForegroundColorAttributeName, nil];
    
    NSAttributedString *hexString = [[NSAttributedString alloc] initWithString:[color hues_hex] attributes:attributes];
    NSAttributedString *rgbString = [[NSAttributedString alloc] initWithString:[color hues_rgb] attributes:attributes];
    NSAttributedString *hslString = [[NSAttributedString alloc] initWithString:[color hues_hsl] attributes:attributes];
    
    [self.hexField setAttributedStringValue:hexString];
    [self.rgbLabel setAttributedStringValue:rgbString];
    [self.hslLabel setAttributedStringValue:hslString];
}

- (void)copyHex:(id)sender {
    [self copyToClipboard:[[[NSColorPanel sharedColorPanel] color] hues_hex]];
}

- (void)copyRGB:(id)sender {
    [self copyToClipboard:[[[NSColorPanel sharedColorPanel] color] hues_rgb]];
}

- (void)copyHSL:(id)sender {
    [self copyToClipboard:[[[NSColorPanel sharedColorPanel] color] hues_hsb]];
}

- (BOOL)hues_frameIsOnScreen:(NSRect)frame {
    for (NSScreen *screen in NSScreen.screens) {
        if (NSIntersectionRect(frame, screen.frame).size.width > 0) {
            return YES;
        }
    }
    return NO;
}

- (NSSplitView *)hues_colorAreaSplitView {
    // The shared color panel keeps its color area and the alpha-bar row in an
    // internal split view. Search for it (it is a direct or nested child of the
    // panel's content view, depending on the macOS version).
    return [self hues_findSplitView:self.colorPanel.contentView];
}

- (NSSplitView *)hues_findSplitView:(NSView *)view {
    if ([view isKindOfClass:[NSSplitView class]]) {
        return (NSSplitView *)view;
    }
    for (NSView *subview in view.subviews) {
        NSSplitView *found = [self hues_findSplitView:subview];
        if (found) return found;
    }
    return nil;
}

- (void)copyToClipboard:(NSString *)value {
    [NSPasteboard.generalPasteboard declareTypes:[NSArray arrayWithObject:NSPasteboardTypeString] owner:self];
    [NSPasteboard.generalPasteboard setString:value forType:NSPasteboardTypeString];
}

#pragma mark - Color input

- (void)controlTextDidChange:(NSNotification *)notification {
    if (notification.object == self.hexField) {
        NSString *value = self.hexField.stringValue;
        NSColor *newColor = [NSColor hues_colorFromHex:value];
        
        if (newColor) {
            [self updateLabelsWithColor:newColor];
            [self.colorPanel setColor:newColor];
        }
    }
}

// Make sure app quits after panel is closed
- (void)windowWillClose:(NSNotification *)notification {
    // Record the window's actual final frame in the same key the panel autosaves
    // to. The panel's own autosave can hold on to a stale frame captured while
    // its internal layout settled at launch, so write the live frame ourselves
    // and drop the autosave name so it does not overwrite this.
    NSRect frame = self.colorPanel.frame;
    NSScreen *screen = self.colorPanel.screen ?: [NSScreen.screens firstObject];
    [self.colorPanel setFrameAutosaveName:@""];
    NSString *frameString = [NSString stringWithFormat:@"%.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f ",
                             frame.origin.x, frame.origin.y, frame.size.width, frame.size.height,
                             screen.frame.origin.x, screen.frame.origin.y, screen.frame.size.width, screen.frame.size.height];
    [NSUserDefaults.standardUserDefaults setObject:frameString forKey:[@"NSWindow Frame " stringByAppendingString:kHuesFrameAutosaveName]];
    [[NSApplication sharedApplication] terminate:nil];
}

@end
