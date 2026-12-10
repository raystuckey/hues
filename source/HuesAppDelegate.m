//
//  HUAppDelegate.m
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

#import "HuesAppDelegate.h"
#import "HuesPreferences.h"
#import "HuesPreferencesController.h"
#import "HuesWindowController.h"
#import "HuesHistoryManager.h"

@implementation HuesAppDelegate

- (void)applicationWillFinishLaunching:(NSNotification *)notification {
    // The shared color panel autosaves its window frame and its internal split
    // view's divider layout. Stale values from older builds — or from the user
    // having used the system color panel — make the panel restore its content
    // at a height the window cannot fit, which is why Hues used to open at
    // maximum height every launch. Clear them before the panel is realized so
    // it starts from its natural layout; HuesWindowController takes over the
    // window frame from there with its own autosave name.
    [NSUserDefaults.standardUserDefaults removeObjectForKey:@"NSWindow Frame NSColorPanel"];
    [NSUserDefaults.standardUserDefaults removeObjectForKey:@"NSSplitView Subview Frames NSColorPanelSplitView"];
    [HuesPreferences registerDefaults];
    [NSColorPanel setPickerMask:[HuesPreferences pickerMask]];
    // Hues is a single-window utility that quits when its window closes, so
    // window restoration does not apply to it. Opt out so that a previous
    // session that was killed or crashed does not hold up launch behind a
    // "restore windows?" prompt.
    [[NSUserDefaults standardUserDefaults] setBool:NO forKey:@"NSQuitAlwaysKeepsWindows"];
    [[NSColorPanel sharedColorPanel] setRestorable:NO];
}

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification {
    self.mainController = [[HuesWindowController alloc] init];
}

- (void)awakeFromNib {
    [HuesHistoryManager sharedManager].menu = self.historyMenu;
}

- (void)showPreferences:(id)sender {
    if (!self.preferencesController) {
        self.preferencesController = [[HuesPreferencesController alloc] initWithWindowNibName:@"HuesPreferences"];
    }
    
    [self.preferencesController showWindow:sender];
}

@end
