#
# Wrapper for finding Vulkan with a minimum-version check that also works
# with CMake versions that lack version support in their bundled FindVulkan
# module (< 3.23).
#
# COMPONENTS / OPTIONAL_COMPONENTS requested by the caller (e.g. glslang,
# SPIRV-Tools) are forwarded to the bundled module so that, when the SDK
# ships them, the corresponding Vulkan::* imported targets become available.
# CMake versions before 3.24 simply ignore the unknown component names.
#

if(Vulkan_FIND_REQUIRED)
    set(_vsg_vulkan_options REQUIRED)
endif()

set(_vsg_vulkan_components "")
if(Vulkan_FIND_COMPONENTS)
    foreach(_c IN LISTS Vulkan_FIND_COMPONENTS)
        if(Vulkan_FIND_REQUIRED_${_c})
            list(APPEND _vsg_vulkan_components ${_c})
        else()
            list(APPEND _vsg_vulkan_optional_components ${_c})
        endif()
    endforeach()
    if(_vsg_vulkan_components)
        list(INSERT _vsg_vulkan_components 0 COMPONENTS)
    endif()
    if(_vsg_vulkan_optional_components)
        list(INSERT _vsg_vulkan_optional_components 0 OPTIONAL_COMPONENTS)
    endif()
endif()

# Force using cmake's bundled FindVulkan module instead of recursing into this wrapper.
set(_vsg_saved_module_path ${CMAKE_MODULE_PATH})
unset(CMAKE_MODULE_PATH)

if(CMAKE_VERSION VERSION_LESS "3.23")
    # The bundled module has no version support; do the version check ourselves.
    find_package(Vulkan ${Vulkan_FIND_VERSION} ${_vsg_vulkan_options}
                 ${_vsg_vulkan_components} ${_vsg_vulkan_optional_components} QUIET)
    if(Vulkan_FIND_VERSION)
        message(STATUS "Using Vulkan version check embedded in vsg")
        vsg_check_min_vulkan_header_version(${Vulkan_FIND_VERSION})
    endif()
else()
    find_package(Vulkan ${Vulkan_FIND_VERSION} ${_vsg_vulkan_options}
                 ${_vsg_vulkan_components} ${_vsg_vulkan_optional_components})
endif()

set(CMAKE_MODULE_PATH ${_vsg_saved_module_path})

unset(_vsg_vulkan_options)
unset(_vsg_vulkan_components)
unset(_vsg_vulkan_optional_components)
unset(_vsg_saved_module_path)
