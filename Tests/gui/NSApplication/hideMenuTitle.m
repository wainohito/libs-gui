/* -hide: and -unhide: swap the title and action of the main menu's Hide
   item.  Called without that item as the sender they look for it, and must
   not take another item with the same title: in Korean, "Show" and the usual
   title of the View menu are the same word, and -unhide: renamed the View
   menu to "Hide". */
#import "ObjectTesting.h"
#import <Foundation/NSAutoreleasePool.h>
#import <Foundation/NSBundle.h>
#import <Foundation/NSString.h>
#import <AppKit/NSApplication.h>
#import <AppKit/NSMenu.h>
#import <AppKit/NSMenuItem.h>

int main(int argc, const char **argv)
{
  START_SET("NSApplication hide menu item title")

  NS_DURING
    [NSApplication sharedApplication];
  NS_HANDLER
    if ([[localException name] isEqualToString: NSInternalInconsistencyException])
      SKIP("It looks like GNUstep backend is not yet installed")
  NS_ENDHANDLER

  /* The titles in the language the test runs in. */
  NSBundle *gui = [NSBundle bundleForLibrary: @"gnustep-gui"];
  NSString *hide = [gui localizedStringForKey: @"Hide" value: @"Hide" table: nil];
  NSString *show = [gui localizedStringForKey: @"Show" value: @"Show" table: nil];
  NSMenu *main = AUTORELEASE([[NSMenu alloc] initWithTitle: @"Main"]);
  id<NSMenuItem> first = [main addItemWithTitle: hide
                                         action: NULL
                                  keyEquivalent: @""];
  id<NSMenuItem> view = [main addItemWithTitle: show
                                        action: NULL
                                 keyEquivalent: @""];
  id<NSMenuItem> item = [main addItemWithTitle: hide
                                        action: @selector(hide:)
                                 keyEquivalent: @"h"];

  [main setSubmenu: AUTORELEASE([[NSMenu alloc] initWithTitle: hide])
           forItem: first];
  [main setSubmenu: AUTORELEASE([[NSMenu alloc] initWithTitle: show])
           forItem: view];
  SEL submenuAction = [view action];
  [NSApp setMainMenu: main];

  [NSApp unhide: nil];
  PASS_EQUAL([view title], show,
    "-unhide: leaves a submenu titled like the Show item alone");
  PASS(sel_isEqual([view action], submenuAction),
    "-unhide: leaves that submenu's action alone");

  [NSApp hide: nil];
  PASS_EQUAL([first title], hide,
    "-hide: leaves a submenu titled like the Hide item alone");
  PASS_EQUAL([item title], show, "-hide: turns the Hide item into Show");
  PASS(sel_isEqual([item action], @selector(unhide:)),
    "-hide: makes the item unhide the application");

  [NSApp unhide: nil];
  PASS_EQUAL([item title], hide, "-unhide: turns the item back into Hide");
  PASS(sel_isEqual([item action], @selector(hide:)),
    "-unhide: makes the item hide the application again");
  PASS_EQUAL([view title], show,
    "-unhide: still leaves the submenu alone");

  END_SET("NSApplication hide menu item title")

  return 0;
}
