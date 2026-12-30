// The button in the title bar that hides the sidebar or shows it. `ui` draws below the title bar only:
// macOS uses the clicks on its view up there to move the window. It has a toolbar there, but an empty one.
#import <AppKit/AppKit.h>

static NSToolbarItemIdentifier const BLSidebar = @"bloodletter.sidebar";

@interface BLTitlebar : NSObject <NSToolbarDelegate>
@property(weak) NSWindow *window;
@end

@implementation BLTitlebar

- (NSArray<NSToolbarItemIdentifier> *)toolbarAllowedItemIdentifiers:(NSToolbar *)toolbar {
	return @[ BLSidebar ];
}

- (NSArray<NSToolbarItemIdentifier> *)toolbarDefaultItemIdentifiers:(NSToolbar *)toolbar {
	return @[ BLSidebar ];
}

- (NSToolbarItem *)toolbar:(NSToolbar *)toolbar itemForItemIdentifier:(NSToolbarItemIdentifier)name willBeInsertedIntoToolbar:(BOOL)inserted {
	NSToolbarItem *item = [[NSToolbarItem alloc] initWithItemIdentifier:name];
	item.label = @"Sidebar";
	item.toolTip = @"Hide the sidebar, or show it";
	item.image = [NSImage imageWithSystemSymbolName:@"sidebar.left" accessibilityDescription:item.toolTip];
	item.bordered = YES;
	item.navigational = YES;
	item.target = self;
	item.action = @selector(press:);
	return item;
}

// Presses Cmd B, because `ui` hands keys to the program but knows nothing of this button.
- (void)press:(id)sender {
	if (!self.window) return;
	[self.window makeKeyWindow];
	[NSApp postEvent:[NSEvent keyEventWithType:NSEventTypeKeyDown location:NSZeroPoint modifierFlags:NSEventModifierFlagCommand
	                                 timestamp:NSProcessInfo.processInfo.systemUptime windowNumber:self.window.windowNumber context:nil
	                                characters:@"b" charactersIgnoringModifiers:@"b" isARepeat:NO keyCode:11]
	         atStart:NO];
}

@end

// Whether the learner asked macOS for less movement.
int32_t bl_reduce_motion(void) { return NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion; }

// Returns whether there was a window to put the button in.
int32_t bl_titlebar_button(void) {
	static BLTitlebar *titlebar;
	for (NSWindow *window in NSApp.windows) {
		if (![window.toolbar.identifier isEqualToString:@"blood.unified"]) continue;
		titlebar = [BLTitlebar new];
		titlebar.window = window;
		window.toolbar.delegate = titlebar;
		window.toolbar.allowsUserCustomization = NO;
		if (window.toolbar.items.count == 0) [window.toolbar insertItemWithItemIdentifier:BLSidebar atIndex:0];
		return 1;
	}
	return 0;
}
