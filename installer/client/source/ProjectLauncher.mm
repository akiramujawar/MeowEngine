#include "ProjectLauncher.hpp"

namespace {
    NSString *CanonicalDirectory(NSString *pPath) {
        if (pPath.length == 0) {
            return nil;
        }

        NSString *directory = pPath.stringByExpandingTildeInPath.stringByStandardizingPath.stringByResolvingSymlinksInPath;
        BOOL isDirectory = NO;
        if (![NSFileManager.defaultManager fileExistsAtPath:directory isDirectory:&isDirectory] || !isDirectory) {
            return nil;
        }
        return directory;
    }

    bool HasFile(NSString *pDirectory, NSString *pRelativePath) {
        if (pDirectory.length == 0) {
            return false;
        }

        BOOL isDirectory = NO;
        return [NSFileManager.defaultManager fileExistsAtPath:[pDirectory stringByAppendingPathComponent:pRelativePath]
                                                  isDirectory:&isDirectory] &&
               !isDirectory;
    }

    bool IsEngineCheckout(NSString *pDirectory) {
        return HasFile(pDirectory, @"CMakeLists.txt") && HasFile(pDirectory, @"engine/examples/Editor.yml");
    }
}// namespace

namespace MeowClient {
    NSString *FindEngineDirectory(NSString *pDirectory) {
        NSString *directory = CanonicalDirectory(pDirectory);
        if (IsEngineCheckout(directory) || HasFile(directory, @"lib/cmake/MeowEngine/MeowEngineConfig.cmake")) {
            return directory;
        }

        NSString *checkout = CanonicalDirectory([directory stringByAppendingPathComponent:@"meowengine"]);
        return IsEngineCheckout(checkout) ? checkout : nil;
    }

    NSString *FindProjectDirectory(NSString *pDirectory) {
        NSString *directory = CanonicalDirectory(pDirectory);
        if (HasFile(directory, @"Sandbox.yml")) {
            return directory;
        }

        NSString *game = CanonicalDirectory([directory stringByAppendingPathComponent:@"game"]);
        return HasFile(game, @"Sandbox.yml") ? game : nil;
    }

    NSString *CreateProject(NSURL *pDestination, NSError **pError) {
        NSFileManager *files = NSFileManager.defaultManager;
        NSURL *parent = pDestination.URLByDeletingLastPathComponent;
        NSString *stagingName = [@".meow-project-" stringByAppendingString:NSUUID.UUID.UUIDString];
        NSURL *staging = [parent URLByAppendingPathComponent:stagingName isDirectory:YES];
        if (![files createDirectoryAtURL:staging withIntermediateDirectories:NO attributes:nil error:pError]) {
            return nil;
        }

        // Publish the scaffold only after every file and folder has been created.
        for (NSString *folder in @[@"assets/world", @"shaders/compiled", @"source"]) {
            NSURL *url = [staging URLByAppendingPathComponent:folder isDirectory:YES];
            if (![files createDirectoryAtURL:url withIntermediateDirectories:YES attributes:nil error:pError]) {
                [files removeItemAtURL:staging error:nullptr];
                return nil;
            }
        }

        NSURL *settings = [staging URLByAppendingPathComponent:@"Sandbox.yml"];
        if (![@"LaunchWorldGuid: 0\n" writeToURL:settings atomically:YES encoding:NSUTF8StringEncoding error:pError] ||
            ![files moveItemAtURL:staging toURL:pDestination error:pError]) {
            [files removeItemAtURL:staging error:nullptr];
            return nil;
        }

        return CanonicalDirectory(pDestination.path);
    }

    NSString *GetProjectName(NSString *pDirectory) {
        if ([pDirectory.lastPathComponent isEqualToString:@"game"]) {
            return pDirectory.stringByDeletingLastPathComponent.lastPathComponent;
        }
        return pDirectory.lastPathComponent;
    }

    NSArray<NSString *> *DiscoverProjects(NSString *pEngineDirectory) {
        if (!IsEngineCheckout(pEngineDirectory)) {
            return @[];
        }

        NSString *projects = [pEngineDirectory.stringByDeletingLastPathComponent stringByAppendingPathComponent:@"meowprojects"];
        NSArray<NSString *> *entries = [NSFileManager.defaultManager contentsOfDirectoryAtPath:projects error:nil];
        NSMutableOrderedSet<NSString *> *found = [NSMutableOrderedSet orderedSet];
        for (NSString *entry in [entries sortedArrayUsingSelector:@selector(localizedStandardCompare:)]) {
            NSString *project = FindProjectDirectory([projects stringByAppendingPathComponent:entry]);
            if (project) {
                [found addObject:project];
            }
        }
        return found.array;
    }

    NSURL *FindEditor(NSString *pEngineDirectory, NSString *pProjectDirectory) {
        NSString *engine = FindEngineDirectory(pEngineDirectory);
        NSString *project = FindProjectDirectory(pProjectDirectory);
        if (!engine || !project) {
            return nil;
        }

        if (IsEngineCheckout(engine)) {
            NSString *workspaceProjects = [engine.stringByDeletingLastPathComponent stringByAppendingPathComponent:@"meowprojects"];
            workspaceProjects = CanonicalDirectory(workspaceProjects);
            if (workspaceProjects && [project hasPrefix:[workspaceProjects stringByAppendingString:@"/"]]) {
                NSString *localEditor = [project stringByAppendingPathComponent:@".cache/clion-native/editor/MeowStandalone"];
                if (HasFile(project, @".cache/clion-native/editor/MeowStandalone") &&
                    [NSFileManager.defaultManager isExecutableFileAtPath:localEditor]) {
                    return [NSURL fileURLWithPath:localEditor];
                }
            }

            NSString *editor = [engine stringByAppendingPathComponent:@"engine/examples/builds/console/MeowStandalone"];
            if (HasFile(engine, @"engine/examples/builds/console/MeowStandalone") &&
                [NSFileManager.defaultManager isExecutableFileAtPath:editor]) {
                return [NSURL fileURLWithPath:editor];
            }
        } else {
            NSString *editor = [engine stringByAppendingPathComponent:@"bin/MeowStandalone"];
            if (HasFile(engine, @"bin/MeowStandalone") && [NSFileManager.defaultManager isExecutableFileAtPath:editor]) {
                return [NSURL fileURLWithPath:editor];
            }
        }

        return nil;
    }

    NSTask *LaunchEditor(NSURL *pExecutable, NSString *pProjectDirectory,
                         void (^pOnExit)(NSTask *), NSError **pError) {
        NSTask *task = [[NSTask alloc] init];
        task.executableURL = pExecutable;
        task.arguments = @[@"--project", pProjectDirectory];
        task.currentDirectoryURL = [NSURL fileURLWithPath:pProjectDirectory isDirectory:YES];
        task.terminationHandler = pOnExit;
        return [task launchAndReturnError:pError] ? task : nil;
    }
}// namespace MeowClient
