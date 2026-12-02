#include "ProjectLauncher.hpp"

#include <cstdlib>

namespace {
    void Expect(BOOL pCondition, NSString *pDescription) {
        if (!pCondition) {
            NSLog(@"%@", pDescription);
            std::exit(1);
        }
    }

    void WriteFixture(NSString *pPath, NSString *pContents, BOOL pExecutable = NO) {
        NSFileManager *files = NSFileManager.defaultManager;
        Expect([files createDirectoryAtPath:pPath.stringByDeletingLastPathComponent
                       withIntermediateDirectories:YES
                                        attributes:nil
                                             error:nullptr],
               @"Could not create fixture directory");
        Expect([pContents writeToFile:pPath atomically:YES encoding:NSUTF8StringEncoding error:nullptr],
               @"Could not write fixture file");
        if (pExecutable) {
            Expect([files setAttributes:@{NSFilePosixPermissions: @0755} ofItemAtPath:pPath error:nullptr],
                   @"Could not set fixture permissions");
        }
    }
}// namespace

int main() {
    @autoreleasepool {
        NSString *root = [NSTemporaryDirectory() stringByAppendingPathComponent:NSUUID.UUID.UUIDString];
        root = root.stringByStandardizingPath;
        NSString *engine = [root stringByAppendingPathComponent:@"meowengine"];
        NSString *bharat = [root stringByAppendingPathComponent:@"meowprojects/Bharat Test"];
        NSString *game = [bharat stringByAppendingPathComponent:@"game"];
        NSString *sdk = [root stringByAppendingPathComponent:@"SDK"];
        NSString *localEditor = [game stringByAppendingPathComponent:@".cache/clion-native/editor/MeowStandalone"];
        NSString *sharedEditor = [engine stringByAppendingPathComponent:@"engine/examples/builds/console/MeowStandalone"];
        NSString *installedEditor = [sdk stringByAppendingPathComponent:@"bin/MeowStandalone"];
        NSString *editorScript = @"#!/bin/sh\nprintf '%s\\n%s\\n' \"$1\" \"$2\" > LaunchArguments.txt\n";

        WriteFixture([engine stringByAppendingPathComponent:@"CMakeLists.txt"], @"# Engine checkout\n");
        WriteFixture([engine stringByAppendingPathComponent:@"engine/examples/Editor.yml"], @"");
        WriteFixture([game stringByAppendingPathComponent:@"Sandbox.yml"], @"LaunchWorldGuid: 0\n");
        WriteFixture([root stringByAppendingPathComponent:@"meowprojects/Old/assets/placeholder"], @"");
        WriteFixture([sdk stringByAppendingPathComponent:@"lib/cmake/MeowEngine/MeowEngineConfig.cmake"], @"");
        WriteFixture(sharedEditor, editorScript, YES);
        WriteFixture(installedEditor, editorScript, YES);

        engine = engine.stringByResolvingSymlinksInPath;
        bharat = bharat.stringByResolvingSymlinksInPath;
        game = game.stringByResolvingSymlinksInPath;
        sdk = sdk.stringByResolvingSymlinksInPath;
        localEditor = localEditor.stringByResolvingSymlinksInPath;
        sharedEditor = sharedEditor.stringByResolvingSymlinksInPath;
        installedEditor = installedEditor.stringByResolvingSymlinksInPath;

        Expect([MeowClient::FindEngineDirectory(root) isEqualToString:engine], @"Workspace must resolve to its Engine checkout");
        Expect([MeowClient::FindProjectDirectory(bharat) isEqualToString:game], @"Bharat folder must resolve to game/");
        Expect([MeowClient::GetProjectName(game) isEqualToString:@"Bharat Test"], @"Project name must use the game parent");
        Expect([MeowClient::DiscoverProjects(engine) isEqualToArray:@[game]], @"Discovery must skip folders without Sandbox.yml");
        Expect([MeowClient::FindEditor(engine, game).path isEqualToString:sharedEditor], @"Checkout editor must be the fallback");

        WriteFixture(localEditor, editorScript, YES);
        NSURL *editor = MeowClient::FindEditor(engine, game);
        Expect([editor.path isEqualToString:localEditor], @"Bharat must use the built project-local editor");
        Expect([MeowClient::FindEditor(sdk, game).path isEqualToString:installedEditor], @"An explicitly selected SDK must supply its own editor");

        NSError *error = nil;
        NSTask *task = MeowClient::LaunchEditor(editor, game, nil, &error);
        Expect(task != nil, error.localizedDescription ?: @"Could not launch fixture editor");
        [task waitUntilExit];
        Expect(task.terminationStatus == 0, @"Fixture editor failed");
        NSString *record = [NSString stringWithContentsOfFile:[game stringByAppendingPathComponent:@"LaunchArguments.txt"]
                                                     encoding:NSUTF8StringEncoding
                                                        error:nullptr];
        Expect([record isEqualToString:[NSString stringWithFormat:@"--project\n%@\n", game]],
               @"Project path must reach the editor as a single argument and working directory");

        NSURL *destination = [NSURL fileURLWithPath:[root stringByAppendingPathComponent:@"meowprojects/New Game"] isDirectory:YES];
        NSString *created = MeowClient::CreateProject(destination, &error);
        Expect(created != nil, error.localizedDescription ?: @"Could not create project");
        Expect([MeowClient::FindProjectDirectory(destination.path) isEqualToString:created],
               @"The new project must be usable by the editor");
        Expect([MeowClient::DiscoverProjects(engine) containsObject:created],
               @"The new project must be discoverable from the workspace");

        for (NSString *folder in @[@"assets/world", @"shaders/compiled", @"source"]) {
            BOOL isDirectory = NO;
            Expect([NSFileManager.defaultManager fileExistsAtPath:[created stringByAppendingPathComponent:folder]
                                                      isDirectory:&isDirectory] &&
                           isDirectory,
                   [@"Missing project directory: " stringByAppendingString:folder]);
        }

        NSString *settings = [created stringByAppendingPathComponent:@"Sandbox.yml"];
        WriteFixture(settings, @"LaunchWorldGuid: 123\n");
        error = nil;
        Expect(MeowClient::CreateProject(destination, &error) == nil && error != nil,
               @"Creating a duplicate project must fail with an error");
        NSString *preserved = [NSString stringWithContentsOfFile:settings encoding:NSUTF8StringEncoding error:nullptr];
        Expect([preserved isEqualToString:@"LaunchWorldGuid: 123\n"], @"Duplicate creation must preserve project settings");

        Expect([NSFileManager.defaultManager removeItemAtPath:root error:nullptr], @"Could not remove test fixture");
    }
    return 0;
}
