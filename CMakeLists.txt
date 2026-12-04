cmake_minimum_required(VERSION 3.15...4.0)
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
  Spectra
  GIT_REPOSITORY https://github.com/yixuan/spectra.git
  GIT_TAG 6841bcbacaa0f0a8446210314e682057a084be4e  # version 1.2.0   
  OVERRIDE_FIND_PACKAGE
)

option(EIGEN_BUILD_CMAKE_PACKAGE "tell Eigen to put the cmake files Chrono wants in eigen3_BINARY_DIR" ON)
option(CH_ENABLE_MODULE_PYTHON "build pyChrono" ON)
option(CH_ENABLE_MODULE_MODAL "enable the Chrono MODAL module." ON)
option(CH_ENABLE_MODULE_IRRLICHT "enable the Chrono MODAL module." OFF)
option(CH_ENABLE_MODULE_VSG "enable the Chrono VSG module." OFF)
option(CH_ENABLE_MODULE_POSTPROCESS "enable the Chrono POSTPROCESS module." OFF)
option(CH_ENABLE_MODULE_PARDISO_MKL "enable the Chrono PARADISO MKL module." OFF)
option(BUILD_DEMOS "Build chrono demo programs" OFF)
option(BUILD_TESTING "Build chrono tests" OFF)
option(BUILD_BENCHMARKING "Build chrono benchmarks" OFF)
#FetchContent_MakeAvailable(Eigen3)
#set(Eigen33_DIR "${eigen_BINARY_DIR}")
#message("Eigen33_DIR is ${Eigen3_DIR}. eigen_BINARY_DIR is ${eigen_BINARY_DIR}.")
#list(APPEND CMAKE_MODULE_PATH "${Eigen3_BINARY_DIR}")
#set(Eigen3_INCLUDE_DIR "${eigen3_SOURCE_DIR}/Eigen")
#message("Eigen3_INCLUDE_DIR is ${EIGEN3_INCLUDE_DIR}. Eigen3 is ${eigen3_SOURCE_DIR}.")
FetchContent_MakeAvailable(Eigen3 Spectra chrono)

#message("Chrono targets: ${CHRONO_TARGETS}")
#install(targets "${CHRONO_TARGETS}" DESTINATION ${SKBUILD_PROJECT_NAME})

