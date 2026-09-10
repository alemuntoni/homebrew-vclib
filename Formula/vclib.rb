class Vclib < Formula
  desc "The Visual Computing Library"
  homepage "https://github.com/cnr-isti-vclab/vclib"
  url "https://github.com/alemuntoni/vclib/archive/refs/tags/v0.0.0.tar.gz"
  sha256 "1095d631a4ea79db19928b22b8e39f532900b6dcc1e809c65e5b143f4edd1a92" # generated with `shasum -a 256 <file>`
  license "MPL-2.0"
  head "https://github.com/cnr-isti-vclab/vclib.git", branch: "main"

  # Build tools
  depends_on "cmake" => :build
  depends_on "ninja" => :build
  
  # System Dependencies
  depends_on "boost"
  depends_on "cgal"
  depends_on "eigen"
  depends_on "embree"
  depends_on "glfw"
  depends_on "gmp"
  depends_on "mpfr"
  depends_on "qt"
  depends_on "tbb"

  # FetchContent Dependencies (Resources)
  
  # bgfx.cmake uses submodules, so we must clone it via git
  resource "bgfx" do
    url "https://github.com/bkaradzic/bgfx.cmake.git",
        tag:      "v1.157.9470-570",
        revision: "27cf316a82962063c3d213a02bf904a3ab644029"
  end

  resource "imgui" do
    url "https://github.com/ocornut/imgui/archive/refs/tags/v1.92.0.tar.gz"
    sha256 "42250c45df2736bcef867ae4ff404d138e5135cd36466c63143b1ea3b1c81091"
  end

  resource "libigl" do
    url "https://github.com/libigl/libigl/archive/refs/tags/v2.6.0.tar.gz"
    sha256 "fe3bf58571cccbef774947261284ccf6b7fdf04fcab5f7181e31931e42a0b14f"
  end

  resource "nlohmann_json" do
    url "https://github.com/nlohmann/json/archive/refs/tags/v3.12.0.tar.gz"
    sha256 "4b92eb0c06d10683f7447ce9406cb97cd4b453be18d7279320f7b2f025c10187"
  end

  resource "poissonrecon" do
    url "https://github.com/mkazhdan/PoissonRecon/archive/262b0f539d404057d1f36e1adc07fc9388678899.tar.gz"
    sha256 "4a07ad091a63cc8403c57a8906b97b41d07c2fd87aa8aad0e7680dac20c4dcd5"
  end

  resource "stb" do
    url "https://github.com/nothings/stb/archive/master.tar.gz"
    sha256 "180c1b5215e96a212a0a0bd8a5212b199fbe06192bdbf122d3877056bd0a7a86"
  end

  resource "tinygltf" do
    url "https://github.com/syoyo/tinygltf/archive/refs/tags/v3.0.0.tar.gz"
    sha256 "456b89f51ec64e0e982bc5e3ab57e945092b3005a8e726b271d202850619c643"
  end

  resource "vcglib" do
    url "https://github.com/cnr-isti-vclab/vcglib/archive/refs/heads/main.tar.gz"
    sha256 "7598d8cfe81002c49b409af06086e6ed62d8175f5c6a398360afb035c1a24501"
  end
  
  def install
    # Prepare dependencies directory
    deps_dir = buildpath/"_deps"
    
    # Stage all resources into their respective folders
    resources.each do |r|
      if r.name == "imgui"
        # imgui requires to be inside a folder named 'imgui' because vclib uses #include <imgui/imgui.h>
        r.stage deps_dir/"imgui-src/imgui"
      elsif r.name == "stb"
        # stb has a hardcoded path in vclib's CMakeLists: ${CMAKE_CURRENT_BINARY_DIR}/stb_include/stb
        r.stage buildpath/"build/3rdparty/stb_include/stb"
      else
        r.stage deps_dir/"#{r.name}-src"
      end
    end

    args = std_cmake_args + %W[
      --preset=vclib-all-install
      -DFETCHCONTENT_SOURCE_DIR_BGFX=#{deps_dir}/bgfx-src
      -DFETCHCONTENT_SOURCE_DIR_IMGUI=#{deps_dir}/imgui-src/imgui
      -DFETCHCONTENT_SOURCE_DIR_LIBIGL=#{deps_dir}/libigl-src
      -DFETCHCONTENT_SOURCE_DIR_NLOHMANN_JSON=#{deps_dir}/nlohmann_json-src
      -DFETCHCONTENT_SOURCE_DIR_POISSONRECON=#{deps_dir}/poissonrecon-src
      -DFETCHCONTENT_SOURCE_DIR_STB=#{buildpath}/build/3rdparty/stb_include/stb
      -DFETCHCONTENT_SOURCE_DIR_TINYGLTF=#{deps_dir}/tinygltf-src
      -DFETCHCONTENT_SOURCE_DIR_VCGLIB=#{deps_dir}/vcglib-src
    ]

    system "cmake", "-S", ".", "-B", "build", "-G", "Ninja", *args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~EOS
      #include <iostream>
      #include <vclib/version.h> 
      int main() {
        std::cout << "VCLib " << VCLIB_VERSION_STRING << " installed successfully!" << std::endl;
        return 0;
      }
    EOS
    system ENV.cxx, "test.cpp", "-std=c++20", "-I#{include}", "-o", "test"
    system "./test"
  end
end
