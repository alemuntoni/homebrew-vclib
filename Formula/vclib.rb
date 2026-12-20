class Vclib < Formula
  desc "The Visual Computing Library"
  homepage "https://github.com/cnr-isti-vclab/vclib"
  url "https://github.com/cnr-isti-vclab/vclib/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "e5faafe39fd3694c4903c92c9a8dddbce74269a43d1850169b4cb2a16bc36ef7" # generated with `shasum -a 256 <file>`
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

  # bgfx.cmake v1.178.9699-627 fetches bx, bimg, and bgfx via FetchContent
  resource "bgfx_cmake" do
    url "https://github.com/bkaradzic/bgfx.cmake/archive/refs/tags/v1.178.9699-627.tar.gz"
    sha256 "a812a12fbf730f38e8da40e8d5e0e4c1fbf5e8418ae531c74c9191cfc98ee283"
  end

  resource "bx" do
    url "https://github.com/bkaradzic/bx/archive/48c6256c69b6e365357ff5d7c05dbafe91ad7b9a.tar.gz"
    sha256 "c405d024c9dc11c5bbe8227c073b33f2d927ffc57927a6489283905172231e58"
  end

  resource "bimg" do
    url "https://github.com/bkaradzic/bimg/archive/8ac8ecf85671fb4923bf8e4ca53c1af38563298a.tar.gz"
    sha256 "9b294fc76ca5adef5cadb72bc3a8a1b58d333735a2dfd79ef8ff3ec29978e8d6"
  end

  resource "bgfx" do
    url "https://github.com/bkaradzic/bgfx/archive/991098b5e9bd56d09c09c8d97ed144b098557d86.tar.gz"
    sha256 "f4151c2b454d8aa18ddf878be7348ca713bab38ecf87bf400e1807749a1ac9e0"
  end

  resource "fastgltf" do
    url "https://github.com/spnda/fastgltf/archive/refs/tags/v1.0.2.tar.gz"
    sha256 "a0c5eb24f39e1fc5f54f104ca30648856f8618a6d8eaf3fcc15f1c0ac65de073"
  end

  # fastgltf v1.0.2 downloads amalgamated simdjson and simdutf via file(DOWNLOAD)
  # unless the files already exist in ${fastgltf_BINARY_DIR}/{simdjson,simdutf}
  resource "simdjson_h" do
    url "https://github.com/simdjson/simdjson/releases/download/v5.3.0/simdjson.h", using: :nounzip
    sha256 "d2a524c7614cb841b7d4d64576990c7adebc7075fa2ca46b7da2e3390e32f48d"
  end

  resource "simdjson_cpp" do
    url "https://github.com/simdjson/simdjson/releases/download/v5.3.0/simdjson.cpp", using: :nounzip
    sha256 "dc1fbb68da44d1886e2c44451650f2082e7afca2f504f1bdffbef3d0634c71bf"
  end

  resource "simdutf_h" do
    url "https://github.com/simdutf/simdutf/releases/download/v9.3.3/simdutf.h", using: :nounzip
    sha256 "90d39faf26030d18a6caec00b34a09ca4855804e7c2a9d59bf93d5d506347486"
  end

  resource "simdutf_cpp" do
    url "https://github.com/simdutf/simdutf/releases/download/v9.3.3/simdutf.cpp", using: :nounzip
    sha256 "566033aa28edfaaa12aff8dfcfc720bc0dea0af1c0a0462bbd903c4cba1814b7"
  end

  resource "imgui" do
    url "https://github.com/ocornut/imgui/archive/refs/tags/v1.93.1-docking.tar.gz"
    sha256 "055a0b9023905e7ad9c0852706a7b19ca4cc8a34e56f4b25732edb9d8efda961"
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
    url "https://github.com/nothings/stb/archive/21866938dc8288aec83f31bb02e655a0d3847cd7.tar.gz"
    sha256 "53acae7521c3456309e5ca44a738819040e2c458b1a8e808d2950abbea5e146c"
  end

  resource "vcglib" do
    url "https://github.com/cnr-isti-vclab/vcglib/archive/refs/tags/2026.12.tar.gz"
    sha256 "8f9758b21b5e810f512e22de80acd3455db9b42d8871a6eaeff79346ae363cb0"
  end

  def install
    # Prepare dependencies directory
    deps_dir = buildpath/"_deps"

    # Stage all resources into their respective folders
    resources.each do |r|
      case r.name
      when "imgui"
        # imgui requires to be inside a folder named 'imgui' because vclib uses #include <imgui/imgui.h>
        r.stage deps_dir/"imgui-src/imgui"
      when "stb"
        # stb has a hardcoded path in vclib's CMakeLists: ${CMAKE_CURRENT_BINARY_DIR}/stb_include/stb
        r.stage buildpath/"build/3rdparty/stb_include/stb"
      when "simdjson_h", "simdjson_cpp"
        # fastgltf checks for pre-populated simdjson files in ${fastgltf_BINARY_DIR}/simdjson
        r.stage { (buildpath/"build/_deps/fastgltf-build/simdjson").install Dir["*"] }
      when "simdutf_h", "simdutf_cpp"
        # fastgltf checks for pre-populated simdutf files in ${fastgltf_BINARY_DIR}/simdutf
        r.stage { (buildpath/"build/_deps/fastgltf-build/simdutf").install Dir["*"] }
      else
        r.stage deps_dir/"#{r.name}-src"
      end
    end

    args = std_cmake_args + %W[
      --preset=vclib-all-install
      -DFETCHCONTENT_SOURCE_DIR_BGFX.CMAKE=#{deps_dir}/bgfx_cmake-src
      -DFETCHCONTENT_SOURCE_DIR_BX=#{deps_dir}/bx-src
      -DFETCHCONTENT_SOURCE_DIR_BIMG=#{deps_dir}/bimg-src
      -DFETCHCONTENT_SOURCE_DIR_BGFX=#{deps_dir}/bgfx-src
      -DFETCHCONTENT_SOURCE_DIR_FASTGLTF=#{deps_dir}/fastgltf-src
      -DFETCHCONTENT_SOURCE_DIR_IMGUI=#{deps_dir}/imgui-src/imgui
      -DFETCHCONTENT_SOURCE_DIR_LIBIGL=#{deps_dir}/libigl-src
      -DFETCHCONTENT_SOURCE_DIR_NLOHMANN_JSON=#{deps_dir}/nlohmann_json-src
      -DFETCHCONTENT_SOURCE_DIR_POISSONRECON=#{deps_dir}/poissonrecon-src
      -DFETCHCONTENT_SOURCE_DIR_STB=#{buildpath}/build/3rdparty/stb_include/stb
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
    system ENV.cxx, "test.cpp", "-std=c++23", "-I#{include}", "-o", "test"
    system "./test"
  end
end
