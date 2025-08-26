// swift-tools-version: 6.2

import PackageDescription

let package = Package(
  name: "UniformTriangleClass",
  products: [
    .executable(name: "UniformTriangleClass", targets: ["UniformTriangleClass"])
  ],
  targets: [
    .systemLibrary(
      name: "CGLFW",
      pkgConfig: "glfw3",
      providers: [
        .brew(["glfw"])
      ]
    ),
    .target(
      name: "CGLAD",
      path: "Sources/CGlad",
      publicHeadersPath: "include"
    ),
    .target(
      name: "CGLLOADER",
      dependencies: ["CGLFW", "CGLAD"],
      publicHeadersPath: "."
    ),
    .executableTarget(
      name: "UniformTriangleClass",
      dependencies: ["CGLFW", "CGLAD", "CGLLOADER"],
      resources: [
        .process("Resources")
      ],
      linkerSettings: [
        .linkedFramework("OpenGL")
      ]
    )
  ]
)
