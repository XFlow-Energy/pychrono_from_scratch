cmake_minimum_required(VERSION 3.15...4.4)
project(${SKBUILD_PROJECT_NAME} LANGUAGES CXX)

include(FetchContent)

find_package(Python COMPONENTS Interpreter Development.Module REQUIRED)
find_package(SWIG COMPONENTS python REQUIRED)

include(UseSWIG)

FetchContent_Declare(
  chrono
  GIT_REPOSITORY https://github.com/xflow-grace/chrono.git
  GIT_TAG 6f0270b899b743e76068d88731b5f76a006394b4 # 9faf13dd8f1128dd75ed233a9627027b0422c3f7  # version 10.0.0        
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
  #OVERRIDE_FIND_PACKAGE
)

option(EIGEN_BUILD_CMAKE_PACKAGE "tell Eigen to put the cmake files Chrono wants in eigen3_BINARY_DIR" ON)
option(CH_ENABLE_MODULE_PYTHON "build pyChrono" ON)
option(CH_ENABLE_MODULE_MODAL "enable the Chrono MODAL module." ON)
option(CH_ENABLE_MODULE_IRRLICHT "enable the Chrono IRRLICHT module." OFF)
option(CH_ENABLE_MODULE_VSG "enable the Chrono VSG module." OFF)
option(CH_ENABLE_MODULE_POSTPROCESS "enable the Chrono POSTPROCESS module." OFF)
option(CH_ENABLE_MODULE_PARDISO_MKL "enable the Chrono PARADISO MKL module." ON)
option(BUILD_DEMOS "Build chrono demo programs" OFF)
#FetchContent_MakeAvailable(Eigen3)
#set(Eigen33_DIR "${eigen_BINARY_DIR}")
#message("Eigen33_DIR is ${Eigen3_DIR}. eigen_BINARY_DIR is ${eigen_BINARY_DIR}.")
#list(APPEND CMAKE_MODULE_PATH "${Eigen3_BINARY_DIR}")
#set(Eigen3_INCLUDE_DIR "${eigen3_SOURCE_DIR}/Eigen")
#message("Eigen3_INCLUDE_DIR is ${EIGEN3_INCLUDE_DIR}. Eigen3 is ${eigen3_SOURCE_DIR}.")
#cmake_print_variables(Python_EXECUTABLE Python_STDLIB Python_STDARCH Python_SITELIB Python_SITEARCH Python_INCLUDE_DIRS Python_LIBRARIES Python_LIBRARY_DIRS Python_RUNTIME_LIBRARY_DIRS)
#cmake_language(PRINT_VARIABLES ALL NAME_REGEX "Python_*")
cmake_language(PRINT_VARIABLES ALL NAME_REGEX "CMAKE_CURRENT_*")
#cmake_language(PRINT_VARIABLES ALL NAME_REGEX "MKL*")

# annoying hacky thing to find where uv/scikit-build-core puts the MKL libraries
# i think Intel packaged them in a nonstandard way
cmake_path(GET Python_STDARCH PARENT_PATH UV_TEMP_BUILD_DIR)
cmake_path(APPEND UV_TEMP_BUILD_DIR Library lib cmake mkl OUTPUT_VARIABLE MKL_CMAKE_DIR)
list(APPEND CMAKE_PREFIX_PATH ${MKL_CMAKE_DIR})

# and similar for Spectra
FetchContent_MakeAvailable(spectra)
#cmake_path(APPEND spectra_SOURCE_DIR include OUTPUT_VARIABLE NORMAL_SPECTRA_INCLUDE_DIR)
cmake_path(APPEND spectra_SOURCE_DIR include OUTPUT_VARIABLE spectra_INCLUDE_DIR)
#set(spectra_INCLUDE_DIR ${NORMAL_SPECTRA_INCLUDE_DIR})
#set(CACHE spectra_INCLUDE_DIR TYPE PATH FORCE VALUE ${NORMAL_SPECTRA_INCLUDE_DIR})
#list(APPEND CMAKE_PREFIX_PATH ${spectra_DIR})

message(STATUS "spectra path: ${spectra_INCLUDE_DIR}")
message(STATUS "prefix path: ${CMAKE_PREFIX_PATH}")

cmake_language(PRINT_VARIABLES ALL NAME_REGEX "spectra*")
#FetchContent_MakeAvailable(chrono Spectra Eigen3)

# OVERRIDE_FIND_PACKAGE should let chrono download its dependencies when it calls find_package for eigen and spectra
FetchContent_MakeAvailable(chrono)

#message("Chrono targets: ${CHRONO_TARGETS}")
#install(targets "${CHRONO_TARGETS}" DESTINATION ${SKBUILD_PROJECT_NAME})

