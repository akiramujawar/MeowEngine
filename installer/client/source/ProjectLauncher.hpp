#pragma once

#import <Foundation/Foundation.h>

namespace MeowClient {
    NSString *FindEngineDirectory(NSString *pDirectory);
    NSString *FindProjectDirectory(NSString *pDirectory);
    NSString *CreateProject(NSURL *pDestination, NSError **pError);
    NSString *GetProjectName(NSString *pDirectory);
    NSArray<NSString *> *DiscoverProjects(NSString *pEngineDirectory);
    NSURL *FindEditor(NSString *pEngineDirectory, NSString *pProjectDirectory);
    NSTask *LaunchEditor(NSURL *pExecutable, NSString *pProjectDirectory,
                         void (^pOnExit)(NSTask *), NSError **pError);
}// namespace MeowClient
