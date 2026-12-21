cmake_minimum_required(VERSION 3.26)

set(PLATFORM "" CACHE STRING "Target platform: macos, linux, windows, ios, ios-simulator or android")
set(ARCH "" CACHE STRING "Target architecture: arm64, x64, aarch64 or arm64-v8a")
if(NOT PLATFORM OR NOT ARCH)
	message(FATAL_ERROR "Configure with -DPLATFORM=<macos|linux|windows|ios|ios-simulator|android> -DARCH=<arm64|x64|aarch64|arm64-v8a>")
endif()

set(B2SLEGACY_MOBILE OFF)
if(PLATFORM STREQUAL "macos")
	set(CMAKE_OSX_ARCHITECTURES arm64)
	set(CMAKE_OSX_DEPLOYMENT_TARGET 14.0)
elseif(PLATFORM STREQUAL "ios" OR PLATFORM STREQUAL "ios-simulator")
	set(B2SLEGACY_MOBILE ON)
	set(CMAKE_SYSTEM_NAME iOS)
	if(PLATFORM STREQUAL "ios-simulator")
		set(CMAKE_OSX_SYSROOT iphonesimulator)
	endif()
	set(CMAKE_OSX_DEPLOYMENT_TARGET 18.0)
	set(CMAKE_OSX_ARCHITECTURES arm64)
elseif(PLATFORM STREQUAL "android")
	set(B2SLEGACY_MOBILE ON)
	set(CMAKE_SYSTEM_NAME Android)
	set(CMAKE_SYSTEM_VERSION 30)
	set(CMAKE_ANDROID_ARCH_ABI arm64-v8a)
	set(CMAKE_ANDROID_STL_TYPE c++_static)
endif()
set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")

file(READ src/B2SLegacyVersion.h version)
string(REGEX MATCH "B2SLEGACY_PLUGIN_VERSION_MAJOR[ ]+([0-9]+)" _tmp ${version})
set(VERSION_MAJOR "${CMAKE_MATCH_1}")
string(REGEX MATCH "B2SLEGACY_PLUGIN_VERSION_MINOR[ ]+([0-9]+)" _tmp ${version})
set(VERSION_MINOR "${CMAKE_MATCH_1}")
string(REGEX MATCH "B2SLEGACY_PLUGIN_VERSION_PATCH[ ]+([0-9]+)" _tmp ${version})
set(VERSION_PATCH "${CMAKE_MATCH_1}")

project(vpx_b2slegacy_plugin VERSION "${VERSION_MAJOR}.${VERSION_MINOR}.${VERSION_PATCH}" LANGUAGES C CXX)

find_package(Git QUIET)
set(B2SLEGACY_PLUGIN_SHA "unknown")
if(GIT_FOUND)
	execute_process(COMMAND "${GIT_EXECUTABLE}" describe --always --dirty --exclude=* --abbrev=7
		WORKING_DIRECTORY "${CMAKE_SOURCE_DIR}" OUTPUT_VARIABLE GIT_SHA OUTPUT_STRIP_TRAILING_WHITESPACE ERROR_QUIET RESULT_VARIABLE GIT_RESULT)
	if(GIT_RESULT EQUAL 0)
		set(B2SLEGACY_PLUGIN_SHA "${GIT_SHA}")
	endif()
endif()
message(STATUS "B2SLegacy plugin ${PROJECT_VERSION} (${B2SLEGACY_PLUGIN_SHA})")

set(THIRD_PARTY_INCLUDE "${CMAKE_SOURCE_DIR}/third-party/include")
set(RUNTIME_DIR "${CMAKE_SOURCE_DIR}/third-party/runtime-libs/${PLATFORM}-${ARCH}")
set(STAGE_DIR "${CMAKE_BINARY_DIR}/b2slegacy")

if(PLATFORM STREQUAL "macos")
	set(SDL_LIBRARY "${RUNTIME_DIR}/libSDL3.0.dylib")
	set(SDL_RUNTIME "${SDL_LIBRARY}")
elseif(PLATFORM STREQUAL "linux")
	set(SDL_LIBRARY "${RUNTIME_DIR}/libSDL3.so.0")
	set(SDL_RUNTIME "${SDL_LIBRARY}")
elseif(PLATFORM STREQUAL "windows")
	set(SDL_LIBRARY "${RUNTIME_DIR}/SDL364.lib")
	set(SDL_RUNTIME "${RUNTIME_DIR}/SDL364.dll")
elseif(PLATFORM STREQUAL "android")
	set(SDL_LIBRARY "${RUNTIME_DIR}/libSDL3.so")
else()
	set(SDL_LIBRARY "${RUNTIME_DIR}/libSDL3.a")
endif()

if(NOT EXISTS "${THIRD_PARTY_INCLUDE}/plugins/VPXPlugin.h" OR NOT EXISTS "${THIRD_PARTY_INCLUDE}/SDL3/SDL.h" OR NOT EXISTS "${SDL_LIBRARY}")
	message(FATAL_ERROR "External dependencies not found, run platforms/${PLATFORM}-${ARCH}/external.sh first")
endif()

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(B2SLEGACY_SOURCES
	src/B2SLegacyPlugin.cpp
	src/common.cpp
	src/Server.cpp
	src/DMDOverlay/DMDOverlay.cpp
	src/classes/AnimationInfo.cpp
	src/classes/B2SAnimation.cpp
	src/classes/B2SAnimationBase.cpp
	src/classes/B2SCollectData.cpp
	src/classes/B2SData.cpp
	src/classes/B2SPlayer.cpp
	src/classes/B2SReelDisplay.cpp
	src/classes/B2SScreen.cpp
	src/classes/B2SSettings.cpp
	src/classes/CollectData.cpp
	src/classes/ControlInfo.cpp
	src/classes/EntryAction.cpp
	src/classes/LEDAreaInfo.cpp
	src/classes/LEDDisplayDigitLocation.cpp
	src/classes/PictureBoxAnimation.cpp
	src/classes/PictureBoxAnimationEntry.cpp
	src/classes/Sound.cpp
	src/collections/AnimationCollection.cpp
	src/collections/ControlCollection.cpp
	src/collections/GenericDictionaryIgnoreCase.cpp
	src/collections/IlluminationGroupCollection.cpp
	src/collections/PictureBoxCollection.cpp
	src/collections/ReelBoxCollection.cpp
	src/collections/ReelDisplayReelBoxCollection.cpp
	src/collections/RunningAnimationsCollection.cpp
	src/collections/ZOrderCollection.cpp
	src/controls/B2SBaseBox.cpp
	src/controls/B2SLEDBox.cpp
	src/controls/B2SPictureBox.cpp
	src/controls/B2SReelBox.cpp
	src/controls/Control.cpp
	src/dream7/Dream7Display.cpp
	src/dream7/Segment.cpp
	src/dream7/SegmentList.cpp
	src/dream7/SegmentNumber.cpp
	src/forms/Form.cpp
	src/forms/FormBackglass.cpp
	src/forms/FormDMD.cpp
	src/utils/GraphicsPath.cpp
	src/utils/Matrix.cpp
	src/utils/PinMAMEAPI.cpp
	src/utils/Timer.cpp
	src/utils/VPXGraphics.cpp
	"${THIRD_PARTY_INCLUDE}/nixie/NixieLayoutFile.cpp"
	"${THIRD_PARTY_INCLUDE}/plugins/ResURIResolver.cpp"
	"${THIRD_PARTY_INCLUDE}/tinyxml2/tinyxml2.cpp")

if(B2SLEGACY_MOBILE)
	# One library, which VPX's library links and its application packages: libB2SLegacyPlugin.so on Android,
	# B2SLegacyPlugin.framework on iOS. It exports the plugin's two entry points and nothing else, because VPX's own B2S and
	# PUP plugins have code of the same names.
	add_library(B2SLegacyPlugin SHARED ${B2SLEGACY_SOURCES})
	set_target_properties(B2SLegacyPlugin PROPERTIES
		C_VISIBILITY_PRESET hidden
		CXX_VISIBILITY_PRESET hidden
		VISIBILITY_INLINES_HIDDEN ON)
	if(ANDROID)
		file(WRITE "${CMAKE_BINARY_DIR}/exports.txt" "{ global: B2SLegacyPluginLoad; B2SLegacyPluginUnload; local: *; };\n")
		target_link_options(B2SLegacyPlugin PRIVATE "-Wl,--version-script=${CMAKE_BINARY_DIR}/exports.txt" -Wl,--gc-sections -Wl,--no-undefined -s)
	else()
		file(WRITE "${CMAKE_BINARY_DIR}/exports.txt" "_B2SLegacyPluginLoad\n_B2SLegacyPluginUnload\n")
		target_link_libraries(B2SLegacyPlugin PRIVATE "-framework Foundation" "-framework UIKit" "-framework CoreFoundation")
		target_link_options(B2SLegacyPlugin PRIVATE "-Wl,-exported_symbols_list,${CMAKE_BINARY_DIR}/exports.txt" -Wl,-dead_strip)
		set_target_properties(B2SLegacyPlugin PROPERTIES
			FRAMEWORK TRUE
			MACOSX_FRAMEWORK_IDENTIFIER "org.vpinball.b2slegacyplugin"
			MACOSX_FRAMEWORK_BUNDLE_VERSION "${PROJECT_VERSION}"
			MACOSX_FRAMEWORK_SHORT_VERSION_STRING "${PROJECT_VERSION}"
			XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED NO)
	endif()
else()
	add_library(B2SLegacyPlugin MODULE ${B2SLEGACY_SOURCES})
	set_target_properties(B2SLegacyPlugin PROPERTIES PREFIX "" OUTPUT_NAME "plugin-b2slegacy" SKIP_BUILD_RPATH ON)
	if(WIN32)
		set_target_properties(B2SLegacyPlugin PROPERTIES OUTPUT_NAME "plugin-b2slegacy64")
	endif()
endif()

if(PLATFORM STREQUAL "macos")
	set_target_properties(B2SLegacyPlugin PROPERTIES SUFFIX ".dylib")
	target_link_options(B2SLegacyPlugin PRIVATE "-Wl,-rpath,@loader_path")
elseif(PLATFORM STREQUAL "linux")
	target_link_options(B2SLegacyPlugin PRIVATE "-Wl,-rpath,$ORIGIN")
elseif(PLATFORM STREQUAL "windows")
	set(OPT_COMMON
		/Ob2
		/O2
		/Oi
		/fp:fast
		/fp:except-
		/Ot
		/GF
		/GS-
		/Gy
		/GR
		/Oy
		/GT
		/GL
		/w44005
		/Zc:__cplusplus
		/std:c++20
	)
	target_compile_options(B2SLegacyPlugin PRIVATE
		$<$<CONFIG:Release>:$<$<COMPILE_LANGUAGE:CXX>:${OPT_COMMON}>>
		$<$<CONFIG:Release>:$<$<COMPILE_LANGUAGE:C>:${OPT_COMMON}>>
	)
	target_link_options(B2SLegacyPlugin PRIVATE
		$<$<CONFIG:Release>:/INCREMENTAL:NO>
		$<$<CONFIG:Release>:/OPT:REF>
		$<$<CONFIG:Release>:/OPT:ICF>
		$<$<CONFIG:Release>:/LTCG>
	)
endif()

target_link_libraries(B2SLegacyPlugin PRIVATE "${SDL_LIBRARY}")
target_include_directories(B2SLegacyPlugin PRIVATE
	"${CMAKE_SOURCE_DIR}/src"
	"${THIRD_PARTY_INCLUDE}")
target_compile_definitions(B2SLegacyPlugin PRIVATE B2SLEGACY_PLUGIN_SHA="${B2SLEGACY_PLUGIN_SHA}")
if(WIN32)
	enable_language(RC)
	target_sources(B2SLegacyPlugin PRIVATE src/B2SLegacyPlugin.rc)
else()
	target_compile_definitions(B2SLegacyPlugin PRIVATE "__forceinline=__attribute__((always_inline)) inline")
endif()

configure_file(src/plugin.cfg.in "${CMAKE_BINARY_DIR}/plugin.cfg" @ONLY)
if(ANDROID)
	set(PLUGIN_STAGE_COMMAND copy "$<TARGET_FILE:B2SLegacyPlugin>" "${CMAKE_SOURCE_DIR}/src/vpx-static-plugin.cmake" "${STAGE_DIR}/")
elseif(B2SLEGACY_MOBILE)
	set(PLUGIN_STAGE_COMMAND copy_directory "$<TARGET_BUNDLE_DIR:B2SLegacyPlugin>" "${STAGE_DIR}/B2SLegacyPlugin.framework"
		COMMAND "${CMAKE_COMMAND}" -E copy "${CMAKE_SOURCE_DIR}/src/vpx-static-plugin.cmake" "${STAGE_DIR}/")
else()
	set(PLUGIN_STAGE_COMMAND copy "${CMAKE_BINARY_DIR}/plugin.cfg" "$<TARGET_FILE:B2SLegacyPlugin>" "${SDL_RUNTIME}" "${STAGE_DIR}/")
endif()
add_custom_target(b2slegacy ALL
	COMMAND "${CMAKE_COMMAND}" -E rm -rf "${STAGE_DIR}"
	COMMAND "${CMAKE_COMMAND}" -E make_directory "${STAGE_DIR}/licenses"
	COMMAND "${CMAKE_COMMAND}" -E ${PLUGIN_STAGE_COMMAND}
	COMMAND "${CMAKE_COMMAND}" -E copy "${CMAKE_SOURCE_DIR}/LICENSE" "${STAGE_DIR}/licenses/license.txt"
	COMMAND "${CMAKE_COMMAND}" -E copy "${RUNTIME_DIR}/SDL3-LICENSE.txt" "${STAGE_DIR}/licenses/"
	COMMENT "Staging the b2slegacy plugin at ${STAGE_DIR}"
	VERBATIM)
add_dependencies(b2slegacy B2SLegacyPlugin)
