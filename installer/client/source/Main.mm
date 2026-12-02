#include "ProjectLauncher.hpp"

#import <AppKit/AppKit.h>

namespace {
    NSString *const EnginePathKey = @"EnginePath";
    NSString *const ProjectPathsKey = @"ProjectPaths";

    NSTextField *MakeLabel(NSString *pText, NSFont *pFont) {
        NSTextField *label = [NSTextField labelWithString:pText];
        label.font = pFont;
        label.lineBreakMode = NSLineBreakByTruncatingTail;
        [label setContentCompressionResistancePriority:NSLayoutPriorityDefaultLow
                                        forOrientation:NSLayoutConstraintOrientationHorizontal];
        return label;
    }
}// namespace

@interface MeowClientApp : NSObject <NSApplicationDelegate, NSTableViewDataSource, NSTableViewDelegate> {
    NSWindow *Window;
    NSTextField *EngineField;
    NSTextField *StatusLabel;
    NSTableView *Table;
    NSButton *RemoveButton;
    NSButton *OpenButton;

    NSString *EngineDirectory;
    NSMutableArray<NSString *> *Projects;
    NSMutableDictionary<NSString *, NSTask *> *ActiveEditors;
}
@end

@implementation MeowClientApp
- (void)applicationDidFinishLaunching:(NSNotification *)pNotification {
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    EngineDirectory = [defaults stringForKey:EnginePathKey];
    Projects = [NSMutableArray array];
    for (id item in [defaults arrayForKey:ProjectPathsKey]) {
        if ([item isKindOfClass:NSString.class] && ![Projects containsObject:item]) {
            [Projects addObject:item];
        }
    }
    ActiveEditors = [NSMutableDictionary dictionary];

    [self BuildMenu];
    [self BuildWindow];
    [self UpdateControls];
    if (EngineDirectory.length == 0) {
        StatusLabel.stringValue = @"Choose an Engine checkout or installed SDK to get started.";
    }

    [Window center];
    [Window makeKeyAndOrderFront:nil];
    [NSApp activateIgnoringOtherApps:YES];
}

- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)pApplication {
    return YES;
}

- (void)BuildMenu {
    NSMenu *menu = [[NSMenu alloc] initWithTitle:@""];
    NSMenuItem *appItem = [[NSMenuItem alloc] initWithTitle:@"MeowClient" action:nil keyEquivalent:@""];
    NSMenu *appMenu = [[NSMenu alloc] initWithTitle:@"MeowClient"];
    [appMenu addItemWithTitle:@"Quit MeowClient" action:@selector(terminate:) keyEquivalent:@"q"];
    appItem.submenu = appMenu;
    [menu addItem:appItem];

    NSMenuItem *projectItem = [[NSMenuItem alloc] initWithTitle:@"Project" action:nil keyEquivalent:@""];
    NSMenu *projectMenu = [[NSMenu alloc] initWithTitle:@"Project"];
    NSMenuItem *create = [projectMenu addItemWithTitle:@"New Project…" action:@selector(OnNewProject:) keyEquivalent:@"n"];
    create.target = self;
    NSMenuItem *add = [projectMenu addItemWithTitle:@"Add Project…" action:@selector(OnAddProject:) keyEquivalent:@"o"];
    add.target = self;
    projectItem.submenu = projectMenu;
    [menu addItem:projectItem];
    NSApp.mainMenu = menu;
}

- (void)BuildWindow {
    Window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 700, 480)
                                         styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable |
                                                   NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable
                                           backing:NSBackingStoreBuffered
                                             defer:NO];
    Window.title = @"MeowClient";
    Window.contentMinSize = NSMakeSize(580, 380);
    Window.releasedWhenClosed = NO;

    NSView *content = Window.contentView;
    NSTextField *engineLabel = MakeLabel(@"Engine", [NSFont boldSystemFontOfSize:13]);
    EngineField = [NSTextField textFieldWithString:@""];
    EngineField.editable = NO;
    EngineField.selectable = YES;
    EngineField.placeholderString = @"Choose an Engine checkout or installed SDK";
    EngineField.lineBreakMode = NSLineBreakByTruncatingMiddle;
    EngineField.accessibilityLabel = @"Engine directory";
    [EngineField setContentHuggingPriority:NSLayoutPriorityDefaultLow forOrientation:NSLayoutConstraintOrientationHorizontal];
    [EngineField setContentCompressionResistancePriority:NSLayoutPriorityDefaultLow forOrientation:NSLayoutConstraintOrientationHorizontal];
    NSButton *choose = [NSButton buttonWithTitle:@"Choose…" target:self action:@selector(OnChooseEngine:)];
    NSStackView *engineRow = [NSStackView stackViewWithViews:@[engineLabel, EngineField, choose]];
    engineRow.alignment = NSLayoutAttributeCenterY;
    engineRow.spacing = 10;

    NSTextField *heading = MakeLabel(@"Game Projects", [NSFont boldSystemFontOfSize:17]);

    Table = [[NSTableView alloc] initWithFrame:NSZeroRect];
    NSTableColumn *projectColumn = [[NSTableColumn alloc] initWithIdentifier:@"Project"];
    [Table addTableColumn:projectColumn];
    Table.headerView = nil;
    Table.columnAutoresizingStyle = NSTableViewUniformColumnAutoresizingStyle;
    Table.usesAlternatingRowBackgroundColors = YES;
    Table.rowHeight = 48;
    Table.dataSource = self;
    Table.delegate = self;
    Table.target = self;
    Table.doubleAction = @selector(OnOpenProject:);
    Table.accessibilityLabel = @"Game projects";

    NSScrollView *scroll = [[NSScrollView alloc] initWithFrame:NSZeroRect];
    scroll.borderType = NSBezelBorder;
    scroll.hasVerticalScroller = YES;
    scroll.documentView = Table;
    [scroll.heightAnchor constraintGreaterThanOrEqualToConstant:150].active = YES;

    NSButton *create = [NSButton buttonWithTitle:@"New Project…" target:self action:@selector(OnNewProject:)];
    NSButton *add = [NSButton buttonWithTitle:@"Add Project…" target:self action:@selector(OnAddProject:)];
    RemoveButton = [NSButton buttonWithTitle:@"Remove" target:self action:@selector(OnRemoveProject:)];
    OpenButton = [NSButton buttonWithTitle:@"Open Editor" target:self action:@selector(OnOpenProject:)];
    OpenButton.keyEquivalent = @"\r";
    OpenButton.bezelColor = NSColor.controlAccentColor;

    NSView *spacer = [[NSView alloc] init];
    [spacer setContentHuggingPriority:NSLayoutPriorityDefaultLow forOrientation:NSLayoutConstraintOrientationHorizontal];
    NSStackView *actions = [NSStackView stackViewWithViews:@[create, add, RemoveButton, spacer, OpenButton]];
    actions.alignment = NSLayoutAttributeCenterY;
    actions.spacing = 8;

    StatusLabel = MakeLabel(@"", [NSFont systemFontOfSize:12]);
    StatusLabel.textColor = NSColor.secondaryLabelColor;
    StatusLabel.accessibilityLabel = @"Status";

    NSStackView *layout = [NSStackView stackViewWithViews:@[engineRow, heading, scroll, actions, StatusLabel]];
    layout.translatesAutoresizingMaskIntoConstraints = NO;
    layout.orientation = NSUserInterfaceLayoutOrientationVertical;
    layout.alignment = NSLayoutAttributeLeading;
    layout.spacing = 12;
    [content addSubview:layout];
    [NSLayoutConstraint activateConstraints:@[
        [layout.topAnchor constraintEqualToAnchor:content.topAnchor
                                         constant:18],
        [layout.leadingAnchor constraintEqualToAnchor:content.leadingAnchor
                                             constant:18],
        [layout.trailingAnchor constraintEqualToAnchor:content.trailingAnchor
                                              constant:-18],
        [layout.bottomAnchor constraintEqualToAnchor:content.bottomAnchor
                                            constant:-16],
        [engineRow.widthAnchor constraintEqualToAnchor:layout.widthAnchor],
        [scroll.widthAnchor constraintEqualToAnchor:layout.widthAnchor],
        [actions.widthAnchor constraintEqualToAnchor:layout.widthAnchor],
        [StatusLabel.widthAnchor constraintEqualToAnchor:layout.widthAnchor],
    ]];
}

- (void)SaveProjects {
    [NSUserDefaults.standardUserDefaults setObject:Projects forKey:ProjectPathsKey];
    [Table reloadData];
}

- (void)UpdateControls {
    EngineField.stringValue = EngineDirectory ?: @"";
    const BOOL selected = Table.selectedRow >= 0;
    RemoveButton.enabled = selected;
    OpenButton.enabled = selected && EngineDirectory.length != 0;
}

- (void)OnChooseEngine:(id)pSender {
    NSOpenPanel *panel = NSOpenPanel.openPanel;
    panel.canChooseDirectories = YES;
    panel.canChooseFiles = NO;
    panel.title = @"Choose the Engine directory";
    panel.prompt = @"Use Engine";
    if (EngineDirectory.length != 0) {
        panel.directoryURL = [NSURL fileURLWithPath:EngineDirectory isDirectory:YES];
    }

    [panel beginSheetModalForWindow:Window
                  completionHandler:^(NSModalResponse pResponse) {
                    if (pResponse != NSModalResponseOK) {
                        return;
                    }
                    NSString *engine = MeowClient::FindEngineDirectory(panel.URL.path);
                    if (!engine) {
                        self->StatusLabel.stringValue = @"Choose a MeowEngine checkout or an installed SDK.";
                        return;
                    }

                    const BOOL firstEngine = self->EngineDirectory.length == 0;
                    self->EngineDirectory = engine;
                    [NSUserDefaults.standardUserDefaults setObject:engine forKey:EnginePathKey];

                    if (firstEngine) {
                        for (NSString *project in MeowClient::DiscoverProjects(engine)) {
                            if (![self->Projects containsObject:project]) {
                                [self->Projects addObject:project];
                            }
                        }
                        [self SaveProjects];
                    }

                    self->StatusLabel.stringValue = self->Projects.count ? @"Select a project to open its editor." : @"Create or add a game project to get started.";
                    [self UpdateControls];
                  }];
}

- (void)SelectProject:(NSString *)pProject {
    NSUInteger index = [Projects indexOfObject:pProject];
    if (index == NSNotFound) {
        index = Projects.count;
        [Projects addObject:pProject];
        [self SaveProjects];
    }
    [Table selectRowIndexes:[NSIndexSet indexSetWithIndex:index] byExtendingSelection:NO];
    [Table scrollRowToVisible:index];
    [self UpdateControls];
}

- (void)OnNewProject:(id)pSender {
    NSSavePanel *panel = NSSavePanel.savePanel;
    panel.title = @"New Game Project";
    panel.prompt = @"Create Project";
    panel.nameFieldLabel = @"Project name:";
    panel.nameFieldStringValue = @"New Game";
    panel.canCreateDirectories = YES;

    NSString *workspaceProjects = [EngineDirectory.stringByDeletingLastPathComponent stringByAppendingPathComponent:@"meowprojects"];
    BOOL isDirectory = NO;
    if (workspaceProjects && [NSFileManager.defaultManager fileExistsAtPath:workspaceProjects isDirectory:&isDirectory] && isDirectory) {
        panel.directoryURL = [NSURL fileURLWithPath:workspaceProjects isDirectory:YES];
    }

    [panel beginSheetModalForWindow:Window
                  completionHandler:^(NSModalResponse pResponse) {
                    if (pResponse != NSModalResponseOK) {
                        return;
                    }

                    NSError *error = nil;
                    NSString *project = MeowClient::CreateProject(panel.URL, &error);
                    if (!project) {
                        self->StatusLabel.stringValue = error.localizedDescription ?: @"Could not create the project.";
                        return;
                    }

                    [self SelectProject:project];
                    self->StatusLabel.stringValue = self->EngineDirectory.length
                                                            ? @"Project created. Open it in the editor to get started."
                                                            : @"Project created. Choose an Engine directory to open it.";
                  }];
}

- (void)OnAddProject:(id)pSender {
    NSOpenPanel *panel = NSOpenPanel.openPanel;
    panel.canChooseDirectories = YES;
    panel.canChooseFiles = NO;
    panel.title = @"Choose the game project directory";
    panel.prompt = @"Add Project";

    [panel beginSheetModalForWindow:Window
                  completionHandler:^(NSModalResponse pResponse) {
                    if (pResponse != NSModalResponseOK) {
                        return;
                    }
                    NSString *project = MeowClient::FindProjectDirectory(panel.URL.path);
                    if (!project) {
                        self->StatusLabel.stringValue = @"Choose a project containing Sandbox.yml.";
                        return;
                    }

                    [self SelectProject:project];
                    self->StatusLabel.stringValue = self->EngineDirectory.length
                                                            ? @"Project ready to open."
                                                            : @"Choose an Engine directory before opening the project.";
                    [self UpdateControls];
                  }];
}

- (void)OnRemoveProject:(id)pSender {
    const NSInteger row = Table.selectedRow;
    if (row < 0) {
        return;
    }
    [Projects removeObjectAtIndex:row];
    [self SaveProjects];
    [self UpdateControls];
    StatusLabel.stringValue = @"Project removed from the list.";
}

- (void)OnOpenProject:(id)pSender {
    const NSInteger row = pSender == Table ? Table.clickedRow : Table.selectedRow;
    if (row < 0 || (NSUInteger) row >= Projects.count) {
        return;
    }

    NSString *project = MeowClient::FindProjectDirectory(Projects[row]);
    if (!project) {
        StatusLabel.stringValue = @"The project folder or Sandbox.yml is missing.";
        return;
    }
    if (!MeowClient::FindEngineDirectory(EngineDirectory)) {
        StatusLabel.stringValue = @"Choose a valid Engine directory before opening a project.";
        return;
    }

    NSString *name = MeowClient::GetProjectName(project);
    if (ActiveEditors[project].running) {
        StatusLabel.stringValue = [NSString stringWithFormat:@"%@ is already open.", name];
        return;
    }

    NSURL *executable = MeowClient::FindEditor(EngineDirectory, project);
    if (!executable) {
        StatusLabel.stringValue = @"No editor executable found. Build the editor for this Engine or project.";
        return;
    }

    __weak MeowClientApp *weakClient = self;
    NSError *error = nil;
    NSTask *task = MeowClient::LaunchEditor(executable, project, ^(NSTask *pTask) { dispatch_async(dispatch_get_main_queue(), ^{
                                                                                      MeowClientApp *client = weakClient;
                                                                                      if (!client || client->ActiveEditors[project] != pTask) {
                                                                                          return;
                                                                                      }
                                                                                      [client->ActiveEditors removeObjectForKey:project];
                                                                                      if (pTask.terminationStatus != 0) {
                                                                                          client->StatusLabel.stringValue = [NSString stringWithFormat:@"%@ editor exited with status %d.",
                                                                                                                                                       name, pTask.terminationStatus];
                                                                                      }
                                                                                    }); }, &error);
    if (!task) {
        StatusLabel.stringValue = error.localizedDescription ?: @"Could not launch the editor.";
        return;
    }

    ActiveEditors[project] = task;
    StatusLabel.stringValue = [NSString stringWithFormat:@"Opened %@.", name];
}

- (NSInteger)numberOfRowsInTableView:(NSTableView *)pTable {
    return Projects.count;
}

- (NSView *)tableView:(NSTableView *)pTable viewForTableColumn:(NSTableColumn *)pColumn row:(NSInteger)pRow {
    NSTableCellView *cell = [pTable makeViewWithIdentifier:@"Project" owner:self];
    if (!cell) {
        cell = [[NSTableCellView alloc] init];
        cell.identifier = @"Project";
        NSTextField *title = MakeLabel(@"", [NSFont systemFontOfSize:14 weight:NSFontWeightMedium]);
        NSTextField *subtitle = MakeLabel(@"", [NSFont systemFontOfSize:11]);
        subtitle.textColor = NSColor.secondaryLabelColor;
        subtitle.lineBreakMode = NSLineBreakByTruncatingMiddle;
        cell.textField = title;

        NSStackView *labels = [NSStackView stackViewWithViews:@[title, subtitle]];
        labels.translatesAutoresizingMaskIntoConstraints = NO;
        labels.orientation = NSUserInterfaceLayoutOrientationVertical;
        labels.alignment = NSLayoutAttributeLeading;
        labels.spacing = 2;
        [cell addSubview:labels];
        [NSLayoutConstraint activateConstraints:@[
            [labels.leadingAnchor constraintEqualToAnchor:cell.leadingAnchor
                                                 constant:8],
            [labels.trailingAnchor constraintEqualToAnchor:cell.trailingAnchor
                                                  constant:-8],
            [labels.centerYAnchor constraintEqualToAnchor:cell.centerYAnchor],
        ]];
    }
    NSString *project = Projects[pRow];
    cell.textField.stringValue = MeowClient::GetProjectName(project);
    NSStackView *labels = (NSStackView *) cell.subviews.firstObject;
    NSTextField *subtitle = (NSTextField *) labels.arrangedSubviews.lastObject;
    subtitle.stringValue = project;
    cell.toolTip = project;
    return cell;
}

- (void)tableViewSelectionDidChange:(NSNotification *)pNotification {
    [self UpdateControls];
}
@end

int main() {
    @autoreleasepool {
        NSApplication *app = NSApplication.sharedApplication;
        MeowClientApp *delegate = [[MeowClientApp alloc] init];
        [app setActivationPolicy:NSApplicationActivationPolicyRegular];
        app.delegate = delegate;
        [app run];
        app.delegate = nil;
    }
    return 0;
}
