import os
import hashlib

def get_uuid(seed):
    h = hashlib.sha1(seed.encode('utf-8')).hexdigest()
    return h[:24].upper()

def make_project():
    source_files = [
        "Source/App.swift",
        "Source/Theme.swift",
        "Source/SystemInfoHelper.swift",
        "Source/Views/DashboardView.swift",
        "Source/Views/CPUView.swift",
        "Source/Views/MemoryView.swift",
        "Source/Views/StorageView.swift",
        "Source/Views/NetworkView.swift",
        "Source/Views/BatteryView.swift",
        "Source/Views/SensorsView.swift"
    ]
    
    resource_files = [
        "Resources/Info.plist",
        "Resources/AppIcon60x60@2x.png",
        "Resources/AppIcon60x60@3x.png",
        "Resources/AppIcon76x76@2x~ipad.png",
        "Resources/AppIcon83.5x83.5@2x~ipad.png"
    ]
    
    project_uuid = get_uuid("PROJECT")
    main_group_uuid = get_uuid("MAIN_GROUP")
    source_group_uuid = get_uuid("SOURCE_GROUP")
    views_group_uuid = get_uuid("VIEWS_GROUP")
    resources_group_uuid = get_uuid("RESOURCES_GROUP")
    products_group_uuid = get_uuid("PRODUCTS_GROUP")
    
    target_uuid = get_uuid("TARGET_HWInfo")
    product_app_uuid = get_uuid("PRODUCT_HWInfo.app")
    
    phase_sources_uuid = get_uuid("PHASE_SOURCES")
    phase_frameworks_uuid = get_uuid("PHASE_FRAMEWORKS")
    phase_resources_uuid = get_uuid("PHASE_RESOURCES")
    
    config_list_project_uuid = get_uuid("CONFIG_LIST_PROJECT")
    config_list_target_uuid = get_uuid("CONFIG_LIST_TARGET")
    
    config_debug_project_uuid = get_uuid("CONFIG_DEBUG_PROJECT")
    config_release_project_uuid = get_uuid("CONFIG_RELEASE_PROJECT")
    config_debug_target_uuid = get_uuid("CONFIG_DEBUG_TARGET")
    config_release_target_uuid = get_uuid("CONFIG_RELEASE_TARGET")
    
    file_ref_lines = []
    source_build_file_lines = []
    resource_build_file_lines = []
    
    source_group_children = []
    views_group_children = []
    resources_group_children = []
    
    file_ref_lines.append(f'\t\t{product_app_uuid} /* HWInfo.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = HWInfo.app; sourceTree = BUILT_PRODUCTS_DIR; }};')
    
    for file_path in source_files:
        ref_uuid = get_uuid("REF_" + file_path)
        build_uuid = get_uuid("BUILD_" + file_path)
        base_name = os.path.basename(file_path)
        
        file_ref_lines.append(f'\t\t{ref_uuid} /* {base_name} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = "{base_name}"; sourceTree = "<group>"; }};')
        source_build_file_lines.append(f'\t\t{build_uuid} /* {base_name} in Sources */ = {{isa = PBXBuildFile; fileRef = {ref_uuid}; }};')
        
        if "Views/" in file_path:
            views_group_children.append(f'\t\t\t\t{ref_uuid} /* {base_name} */,')
        else:
            source_group_children.append(f'\t\t\t\t{ref_uuid} /* {base_name} */,')
            
    source_group_children.append(f'\t\t\t\t{views_group_uuid} /* Views */,')
    
    for file_path in resource_files:
        ref_uuid = get_uuid("REF_" + file_path)
        base_name = os.path.basename(file_path)
        
        file_type = "text.plist.xml" if base_name.endswith(".plist") else "image.png"
        
        file_ref_lines.append(f'\t\t{ref_uuid} /* {base_name} */ = {{isa = PBXFileReference; lastKnownFileType = {file_type}; path = "{base_name}"; sourceTree = "<group>"; }};')
        
        if not base_name.endswith(".plist"):
            build_uuid = get_uuid("BUILD_" + file_path)
            resource_build_file_lines.append(f'\t\t{build_uuid} /* {base_name} in Resources */ = {{isa = PBXBuildFile; fileRef = {ref_uuid}; }};')
            
        resources_group_children.append(f'\t\t\t\t{ref_uuid} /* {base_name} */,')
        
    pbxproj = f"""// !$*UTF8*$!
{{
	archiveVersion = 1;
	classes = {{
	}};
	objectVersion = 56;
	objects = {{

/* Begin PBXBuildFile section */
"""
    for line in source_build_file_lines:
        pbxproj += line + "\n"
    for line in resource_build_file_lines:
        pbxproj += line + "\n"
    pbxproj += """/* End PBXBuildFile section */

/* Begin PBXFileReference section */
"""
    for line in file_ref_lines:
        pbxproj += line + "\n"
    pbxproj += f"""/* End PBXFileReference section */

/* Begin PBXFrameworksBuildPhase section */
	{phase_frameworks_uuid} /* Frameworks */ = {{
		isa = PBXFrameworksBuildPhase;
		buildActionMask = 2147483647;
		files = (
		);
		runOnlyForDeploymentPostprocessing = 0;
	}};
/* End PBXFrameworksBuildPhase section */

/* Begin PBXGroup section */
	{main_group_uuid} = {{
		isa = PBXGroup;
		children = (
			{source_group_uuid} /* Source */,
			{resources_group_uuid} /* Resources */,
			{products_group_uuid} /* Products */,
		);
		sourceTree = "<group>";
	}};
	{source_group_uuid} /* Source */ = {{
		isa = PBXGroup;
		children = (
"""
    for child in source_group_children:
        pbxproj += child + "\n"
    pbxproj += f"""		);
		path = Source;
		sourceTree = "<group>";
	}};
	{views_group_uuid} /* Views */ = {{
		isa = PBXGroup;
		children = (
"""
    for child in views_group_children:
        pbxproj += child + "\n"
    pbxproj += f"""		);
		path = Views;
		sourceTree = "<group>";
	}};
	{resources_group_uuid} /* Resources */ = {{
		isa = PBXGroup;
		children = (
"""
    for child in resources_group_children:
        pbxproj += child + "\n"
    pbxproj += f"""		);
		path = Resources;
		sourceTree = "<group>";
	}};
	{products_group_uuid} /* Products */ = {{
		isa = PBXGroup;
		children = (
			{product_app_uuid} /* HWInfo.app */,
		);
		name = Products;
		sourceTree = "<group>";
	}};
/* End PBXGroup section */

/* Begin PBXNativeTarget section */
	{target_uuid} /* HWInfo */ = {{
		isa = PBXNativeTarget;
		buildConfigurationList = {config_list_target_uuid} /* Build configuration list for PBXNativeTarget "HWInfo" */;
		buildPhases = (
			{phase_sources_uuid} /* Sources */,
			{phase_frameworks_uuid} /* Frameworks */,
			{phase_resources_uuid} /* Resources */,
		);
		buildRules = (
		);
		dependencies = (
		);
		name = HWInfo;
		productName = HWInfo;
		productReference = {product_app_uuid} /* HWInfo.app */;
		productType = "com.apple.product-type.application";
	}};
/* End PBXNativeTarget section */

/* Begin PBXProject section */
	{project_uuid} /* Project object */ = {{
		isa = PBXProject;
		attributes = {{
			BuildIndependentTargetsInParallel = 1;
			LastSwiftUpdateCheck = 1400;
			LastUpgradeCheck = 1400;
			TargetAttributes = {{
				{target_uuid} = {{
					CreatedOnToolsVersion = 14.0;
					DevelopmentTeam = "";
				}};
			}};
		}};
		buildConfigurationList = {config_list_project_uuid} /* Build configuration list for PBXProject "HWInfo" */;
		compatibilityVersion = "Xcode 14.0";
		developmentRegion = en;
		hasScannedForEncodings = 0;
		knownRegions = (
			en,
			Base,
		);
		mainGroup = {main_group_uuid};
		productRefGroup = {products_group_uuid} /* Products */;
		projectDirPath = "";
		projectRoot = "";
		targets = (
			{target_uuid} /* HWInfo */,
		);
	}};
/* End PBXProject section */

/* Begin PBXResourcesBuildPhase section */
	{phase_resources_uuid} /* Resources */ = {{
		isa = PBXResourcesBuildPhase;
		buildActionMask = 2147483647;
		files = (
"""
    for file_path in resource_files:
        base_name = os.path.basename(file_path)
        if not base_name.endswith(".plist"):
            build_uuid = get_uuid("BUILD_" + file_path)
            pbxproj += f'\t\t\t\t{build_uuid} /* {base_name} in Resources */,\n'
            
    pbxproj += f"""		);
		runOnlyForDeploymentPostprocessing = 0;
	}};
/* End PBXResourcesBuildPhase section */

/* Begin PBXSourcesBuildPhase section */
	{phase_sources_uuid} /* Sources */ = {{
		isa = PBXSourcesBuildPhase;
		buildActionMask = 2147483647;
		files = (
"""
    for file_path in source_files:
        base_name = os.path.basename(file_path)
        build_uuid = get_uuid("BUILD_" + file_path)
        pbxproj += f'\t\t\t\t{build_uuid} /* {base_name} in Sources */,\n'
        
    pbxproj += f"""		);
		runOnlyForDeploymentPostprocessing = 0;
	}};
/* End PBXSourcesBuildPhase section */

/* Begin XCBuildConfiguration section */
	{config_debug_project_uuid} /* Debug */ = {{
		isa = XCBuildConfiguration;
		buildSettings = {{
			ALWAYS_SEARCH_USER_PATHS = NO;
			CLANG_ANALYZER_NONNULL = YES;
			CLANG_ANALYZER_NUMBER_OBJECT_CONVERSION = YES_AGGRESSIVE;
			CLANG_CXX_LANGUAGE_STANDARD = "gnu++20";
			CLANG_CXX_LIBRARY = "libc++";
			CLANG_ENABLE_MODULES = YES;
			CLANG_ENABLE_OBJC_ARC = YES;
			CLANG_ENABLE_OBJC_WEAK = YES;
			CLANG_WARN_BLOCK_CAPTURE_AUTORELEASING = YES;
			CLANG_WARN_BOOL_CONVERSION = YES;
			CLANG_WARN_COMMA = YES;
			CLANG_WARN_CONSTANT_CONVERSION = YES;
			CLANG_WARN_DEPRECATED_OBJC_IMPLEMENTATIONS = YES;
			CLANG_WARN_DIRECT_OBJC_PREPROCESS = YES;
			CLANG_WARN_DOCUMENTATION_COMMENTS = YES;
			CLANG_WARN_EMPTY_BODY = YES;
			CLANG_WARN_ENUM_CONVERSION = YES;
			CLANG_WARN_INFINITE_RECURSION = YES;
			CLANG_WARN_INT_CONVERSION = YES;
			CLANG_WARN_NON_LITERAL_NULL_CONVERSION = YES;
			CLANG_WARN_OBJC_IMPLICIT_RETAIN_SELF = YES;
			CLANG_WARN_OBJC_LITERAL_CONVERSION = YES;
			CLANG_WARN_OBJC_ROOT_CLASS = YES_ERROR;
			CLANG_WARN_QUOTED_INCLUDE_IN_FRAMEWORK_HEADER = YES;
			CLANG_WARN_RANGE_LOOP_ANALYSIS = YES;
			CLANG_WARN_STRICT_PROTOTYPES = YES;
			CLANG_WARN_SUSPICIOUS_MOVE = YES;
			CLANG_WARN_UNGUARDED_AVAILABILITY = YES_AGGRESSIVE;
			CLANG_WARN_UNREACHABLE_CODE = YES;
			COPY_PHASE_STRIP = NO;
			DEBUG_INFORMATION_FORMAT = dwarf;
			ENABLE_STRICT_OBJC_MSGSEND = YES;
			ENABLE_TESTABILITY = YES;
			GCC_C_LANGUAGE_STANDARD = gnu11;
			GCC_DYNAMIC_NO_PIC = NO;
			GCC_NO_COMMON_BLOCKS = YES;
			GCC_OPTIMIZATION_LEVEL = 0;
			GCC_PREPROCESSOR_DEFINITIONS = (
				"DEBUG=1",
				"$(inherited)",
			);
			GCC_WARN_64_TO_32_BIT_CONVERSION = YES;
			GCC_WARN_ABOUT_RETURN_TYPE = YES_ERROR;
			GCC_WARN_UNDECLARED_SELECTOR = YES;
			GCC_WARN_UNINITIALIZED_ACTUAL = YES_AGGRESSIVE;
			GCC_WARN_UNUSED_FUNCTION = YES;
			GCC_WARN_UNUSED_VARIABLE = YES;
			IPHONEOS_DEPLOYMENT_TARGET = "16.0";
			MTL_ENABLE_DEBUG_INFO = INCLUDE_SOURCE;
			MTL_FAST_MATH = YES;
			ONLY_ACTIVE_ARCH = YES;
			SDKROOT = iphoneos;
			SWIFT_ACTIVE_COMPILATION_CONDITIONS = DEBUG;
			SWIFT_OPTIMIZATION_LEVEL = "-Onone";
		}};
		name = Debug;
	}};
	{config_release_project_uuid} /* Release */ = {{
		isa = XCBuildConfiguration;
		buildSettings = {{
			ALWAYS_SEARCH_USER_PATHS = NO;
			CLANG_ANALYZER_NONNULL = YES;
			CLANG_ANALYZER_NUMBER_OBJECT_CONVERSION = YES_AGGRESSIVE;
			CLANG_CXX_LANGUAGE_STANDARD = "gnu++20";
			CLANG_CXX_LIBRARY = "libc++";
			CLANG_ENABLE_MODULES = YES;
			CLANG_ENABLE_OBJC_ARC = YES;
			CLANG_ENABLE_OBJC_WEAK = YES;
			CLANG_WARN_BLOCK_CAPTURE_AUTORELEASING = YES;
			CLANG_WARN_BOOL_CONVERSION = YES;
			CLANG_WARN_COMMA = YES;
			CLANG_WARN_CONSTANT_CONVERSION = YES;
			CLANG_WARN_DEPRECATED_OBJC_IMPLEMENTATIONS = YES;
			CLANG_WARN_DIRECT_OBJC_PREPROCESS = YES;
			CLANG_WARN_DOCUMENTATION_COMMENTS = YES;
			CLANG_WARN_EMPTY_BODY = YES;
			CLANG_WARN_ENUM_CONVERSION = YES;
			CLANG_WARN_INFINITE_RECURSION = YES;
			CLANG_WARN_INT_CONVERSION = YES;
			CLANG_WARN_NON_LITERAL_NULL_CONVERSION = YES;
			CLANG_WARN_OBJC_IMPLICIT_RETAIN_SELF = YES;
			CLANG_WARN_OBJC_LITERAL_CONVERSION = YES;
			CLANG_WARN_OBJC_ROOT_CLASS = YES_ERROR;
			CLANG_WARN_QUOTED_INCLUDE_IN_FRAMEWORK_HEADER = YES;
			CLANG_WARN_RANGE_LOOP_ANALYSIS = YES;
			CLANG_WARN_STRICT_PROTOTYPES = YES;
			CLANG_WARN_SUSPICIOUS_MOVE = YES;
			CLANG_WARN_UNGUARDED_AVAILABILITY = YES_AGGRESSIVE;
			CLANG_WARN_UNREACHABLE_CODE = YES;
			COPY_PHASE_STRIP = NO;
			DEBUG_INFORMATION_FORMAT = "dwarf-with-dsym";
			ENABLE_NS_ASSERTIONS = NO;
			ENABLE_STRICT_OBJC_MSGSEND = YES;
			GCC_C_LANGUAGE_STANDARD = gnu11;
			GCC_NO_COMMON_BLOCKS = YES;
			GCC_WARN_64_TO_32_BIT_CONVERSION = YES;
			GCC_WARN_ABOUT_RETURN_TYPE = YES_ERROR;
			GCC_WARN_UNDECLARED_SELECTOR = YES;
			GCC_WARN_UNINITIALIZED_ACTUAL = YES_AGGRESSIVE;
			GCC_WARN_UNUSED_FUNCTION = YES;
			GCC_WARN_UNUSED_VARIABLE = YES;
			IPHONEOS_DEPLOYMENT_TARGET = "16.0";
			MTL_ENABLE_DEBUG_INFO = NO;
			MTL_FAST_MATH = YES;
			SDKROOT = iphoneos;
			SWIFT_COMPILATION_MODE = wholemodule;
			SWIFT_OPTIMIZATION_LEVEL = "-O";
			VALIDATE_PRODUCT = YES;
		}};
		name = Release;
	}};
	{config_debug_target_uuid} /* Debug */ = {{
		isa = XCBuildConfiguration;
		buildSettings = {{
			ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;
			ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;
			CODE_SIGN_STYLE = Automatic;
			CURRENT_PROJECT_VERSION = 1;
			DEVELOPMENT_ASSETS = "";
			GENERATE_INFOPLIST_FILE = NO;
			INFOPLIST_FILE = Resources/Info.plist;
			LD_RUNPATH_SEARCH_PATHS = (
				"$(inherited)",
				"@executable_path/Frameworks",
			);
			MARKETING_VERSION = "1.0";
			PRODUCT_BUNDLE_IDENTIFIER = com.tiwut.hwinfo;
			PRODUCT_NAME = "$(TARGET_NAME)";
			SWIFT_EMIT_LOC_STRINGS = YES;
			SWIFT_VERSION = "5.0";
			TARGETED_DEVICE_FAMILY = 2;
		}};
		name = Debug;
	}};
	{config_release_target_uuid} /* Release */ = {{
		isa = XCBuildConfiguration;
		buildSettings = {{
			ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;
			ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;
			CODE_SIGN_STYLE = Automatic;
			CURRENT_PROJECT_VERSION = 1;
			DEVELOPMENT_ASSETS = "";
			GENERATE_INFOPLIST_FILE = NO;
			INFOPLIST_FILE = Resources/Info.plist;
			LD_RUNPATH_SEARCH_PATHS = (
				"$(inherited)",
				"@executable_path/Frameworks",
			);
			MARKETING_VERSION = "1.0";
			PRODUCT_BUNDLE_IDENTIFIER = com.tiwut.hwinfo;
			PRODUCT_NAME = "$(TARGET_NAME)";
			SWIFT_EMIT_LOC_STRINGS = YES;
			SWIFT_VERSION = "5.0";
			TARGETED_DEVICE_FAMILY = 2;
		}};
		name = Release;
	}};
/* End XCBuildConfiguration section */

/* Begin XCConfigurationList section */
	{config_list_project_uuid} /* Build configuration list for PBXProject "HWInfo" */ = {{
		isa = XCConfigurationList;
		buildConfigurations = (
			{config_debug_project_uuid} /* Debug */,
			{config_release_project_uuid} /* Release */,
		);
		defaultConfigurationIsVisible = 0;
		defaultConfigurationName = Release;
	}};
	{config_list_target_uuid} /* Build configuration list for PBXNativeTarget "HWInfo" */ = {{
		isa = XCConfigurationList;
		buildConfigurations = (
			{config_debug_target_uuid} /* Debug */,
			{config_release_target_uuid} /* Release */,
		);
		defaultConfigurationIsVisible = 0;
		defaultConfigurationName = Release;
	}};
/* End XCConfigurationList section */
	}};
	rootObject = {project_uuid} /* Project object */;
}}
"""
    os.makedirs("HWInfo.xcodeproj/project.xcworkspace", exist_ok=True)
    os.makedirs("HWInfo.xcodeproj/xcshareddata/xcschemes", exist_ok=True)
    
    with open("HWInfo.xcodeproj/project.pbxproj", "w") as f:
        f.write(pbxproj)
        
    workspace_data = """<?xml version="1.0" encoding="UTF-8"?>
<Workspace
   version = "1.0">
   <FileRef
      location = "self:">
   </FileRef>
</Workspace>
"""
    with open("HWInfo.xcodeproj/project.xcworkspace/contents.xcworkspacedata", "w") as f:
        f.write(workspace_data)
        
    scheme = f"""<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "1400"
   version = "1.3">
   <BuildAction
      parallelizeBuildables = "YES"
      buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "YES"
            buildForProfiling = "YES"
            buildForArchiving = "YES"
            buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{target_uuid}"
               BuildableName = "HWInfo.app"
               BlueprintName = "HWInfo"
               ReferencedContainer = "container:HWInfo.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "com.apple.dt.Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "com.apple.dt.Xcode.DebuggerFoundation.Launcher.LLDB"
      shouldUseLaunchSchemeArgsEnv = "YES">
      <Testables>
      </Testables>
   </TestAction>
   <LaunchAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "com.apple.dt.Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "com.apple.dt.Xcode.DebuggerFoundation.Launcher.LLDB"
      launchStyle = "0"
      useLaunchSchemeArgsEnv = "YES"
      ignoringPersistentStateOnLaunch = "NO"
      debugDocumentVersioning = "YES"
      debugServiceExtension = "internal"
      allowLocationSimulation = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{target_uuid}"
            BuildableName = "HWInfo.app"
            BlueprintName = "HWInfo"
            ReferencedContainer = "container:HWInfo.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction
      buildConfiguration = "Release"
      shouldUseLaunchSchemeArgsEnv = "YES"
      savedToolIdentifier = ""
      useLaunchSchemeArgsEnv = "YES"
      ignoringPersistentStateOnLaunch = "NO"
      debugDocumentVersioning = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{target_uuid}"
            BuildableName = "HWInfo.app"
            BlueprintName = "HWInfo"
            ReferencedContainer = "container:HWInfo.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction
      buildConfiguration = "Debug">
   </AnalyzeAction>
   <ArchiveAction
      buildConfiguration = "Release"
      revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
"""
    with open(f"HWInfo.xcodeproj/xcshareddata/xcschemes/HWInfo.xcscheme", "w") as f:
        f.write(scheme)
        
    print("HWInfo.xcodeproj successfully generated!")

if __name__ == "__main__":
    make_project()
