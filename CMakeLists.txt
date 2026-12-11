cmake_minimum_required(VERSION 3.15...4.4)
project(${SKBUILD_PROJECT_NAME} LANGUAGES CXX)

include(FetchContent)

find_package(Python COMPONENTS Interpreter Development.Module REQUIRED)
find_package(SWIG COMPONENTS python REQUIRED)

include(UseSWIG)

file(GLOB patch_list ${CMAKE_CURRENT_LIST_DIR}/chrono_patches/*.patch)
list(LENGTH patch_list patch_count)

if(NOT patch_count)
  message(FATAL_ERROR "You should have at least one chrono patch!")
endif()
set(patch_chrono git apply ${patch_list})

message(STATUS "patch command ${patch_chrono}")

FetchContent_Declare(
  chrono
  GIT_REPOSITORY https://github.com/xflow-grace/chrono.git
  GIT_TAG 6f0270b899b743e76068d88731b5f76a006394b4 # 9faf13dd8f1128dd75ed233a9627027b0422c3f7  # version 10.0.0        
  PATCH_COMMAND ${patch_chrono} 
  # keep the patch from failing in some weird circumstances
  UPDATE_DISCONNECTED 1
)

# chrono dependency
FetchContent_Declare(
  Eigen3
  GIT_REPOSITORY https://gitlab.com/libeigen/eigen.git
  GIT_TAG bc3b39870ecb690a623a3f49149a358b95c5781d  # version 5.0.1    
  OVERRIDE_FIND_PACKAGE
)

# chrono modal dependency
FetchContent_Declare(
  spectra
  GIT_REPOSITORY https://github.com/yixuan/spectra.git
  GIT_TAG c4775ea4f2bbb10f95d4c4c4b7554f6ebcf0e9e7  # develop branch with KrylovSchurGEigsSolver.h   
)

option(EIGEN_BUILD_CMAKE_PACKAGE "tell Eigen to put the cmake files Chrono wants in eigen3_BINARY_DIR" ON)
option(CH_ENABLE_MODULE_PYTHON "build pyChrono" ON)
option(CH_ENABLE_MODULE_MODAL "enable the Chrono MODAL module." ON)
option(CH_ENABLE_MODULE_IRRLICHT "enable the Chrono IRRLICHT module." OFF)
option(CH_ENABLE_MODULE_VSG "enable the Chrono VSG module." OFF)
option(CH_ENABLE_MODULE_POSTPROCESS "enable the Chrono POSTPROCESS module." OFF)
option(CH_ENABLE_MODULE_PARDISO_MKL "enable the Chrono PARADISO MKL module." ON)
option(BUILD_DEMOS "Build chrono demo programs" OFF)

# annoying hacky thing to find where uv/scikit-build-core puts the MKL libraries
# i think Intel packaged them in a nonstandard way
cmake_path(GET Python_STDARCH PARENT_PATH UV_TEMP_BUILD_DIR)
cmake_path(APPEND UV_TEMP_BUILD_DIR Library lib cmake mkl OUTPUT_VARIABLE MKL_CMAKE_DIR)
list(APPEND CMAKE_PREFIX_PATH ${MKL_CMAKE_DIR})

# and similar for Spectra
# can't OVERRIDE_FIND_PACKAGE here because chrono looks in the wrong place and we have to tell it
FetchContent_MakeAvailable(spectra)
cmake_path(APPEND spectra_SOURCE_DIR include OUTPUT_VARIABLE spectra_INCLUDE_DIR)

message(STATUS "spectra path: ${spectra_INCLUDE_DIR}")
message(STATUS "prefix path: ${CMAKE_PREFIX_PATH}")
#set(CH_INSTALL_PYTHON ${SKBUILD_PLATLIB_DIR})
#set(CH_INSTALL_PYTHON ${SKBUILD_PLATLIB_DIR} CACHE INTERNAL "" FORCE)
#message(STATUS "CH_INSTALL_PYTHON: ${CH_INSTALL_PYTHON}")
set(DBG_SCRIPT ON CACHE INTERNAL "" FORCE)
set(CH_CONDA_INSTALL ON)
set(CH_INSTALL_PYTHON_PACKAGE ${SKBUILD_PLATLIB_DIR})
set(CH_PYCHRONO_DATA_PATH "bin") # pychrono_data_path is relative. i think this is for it to find the dlls?
#set(CHPY_LIBRARY_OUTPUT_DIRECTORY ${SKBUILD_DATA_DIR})
message(STATUS "CH_INSTALL_PYTHON_PACKAGE: ${CH_INSTALL_PYTHON_PACKAGE}")
message(STATUS "CH_PYCHRONO_DATA_PATH: ${CH_PYCHRONO_DATA_PATH}")

# put chrono_core in pychrono.libs

# OVERRIDE_FIND_PACKAGE should let chrono download its dependencies when it calls find_package for eigen
FetchContent_MakeAvailable(chrono)

#install(targets ${CHRONO_TARGETS} DESTINATION ${SKBUILD_PROJECT_NAME})

