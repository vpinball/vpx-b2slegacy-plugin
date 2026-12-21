# Read by VPX's build to add this plugin where VPX cannot load plugins when it runs (iOS, Android):
#   cmake -DVPX_EXTRA_STATIC_PLUGIN_DIRS=<this folder> ...

if(PLATFORM STREQUAL "android")
   set(B2SLEGACY_PLUGIN_LIBRARY "${CMAKE_CURRENT_LIST_DIR}/libB2SLegacyPlugin.so")
   list(APPEND VPX_EXTRA_STATIC_PLUGIN_LIBS "${B2SLEGACY_PLUGIN_LIBRARY}")
elseif(PLATFORM STREQUAL "ios" OR PLATFORM STREQUAL "ios-simulator")
   set(B2SLEGACY_PLUGIN_LIBRARY "${CMAKE_CURRENT_LIST_DIR}/B2SLegacyPlugin.framework")
   list(APPEND VPX_EXTRA_STATIC_PLUGIN_LIBS "${B2SLEGACY_PLUGIN_LIBRARY}/B2SLegacyPlugin")
else()
   message(FATAL_ERROR "The B2SLegacy plugin is not available for ${PLATFORM} this way")
endif()
if(NOT EXISTS "${B2SLEGACY_PLUGIN_LIBRARY}")
   message(FATAL_ERROR "${CMAKE_CURRENT_LIST_DIR} holds no B2SLegacy plugin built for ${PLATFORM}")
endif()

list(APPEND VPX_EXTRA_STATIC_PLUGINS B2SLegacy)
list(APPEND VPX_EXTRA_STATIC_PLUGIN_RUNTIME_FILES "${B2SLEGACY_PLUGIN_LIBRARY}")
