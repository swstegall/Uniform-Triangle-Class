@preconcurrency import CGLAD
import CGLFW
import CGLLOADER

let drawAsWireframe = false

let framebufferSizeCallback: GLFWframebuffersizefun = { _, width, height in
  print("Resizing window to \(width)x\(height).")
  glViewport(0, 0, width, height)
}

func processInput(window: OpaquePointer!) {
  if glfwGetKey(window, GLFW_KEY_ESCAPE) == GLFW_PRESS {
    print("Closing window since user hit ESC.")
    glfwSetWindowShouldClose(window, GLFW_TRUE)
  }
}

let vertices: [Float] = [
  0.5, -0.5, 0.0, 1.0, 0.0, 0.0,
 -0.5, -0.5, 0.0, 0.0, 1.0, 0.0,
  0.0,  0.5, 0.0, 0.0, 0.0, 1.0
]

@main
class UniformTriangleClass {
  static func main() {
    setupOpenGLContext()
    guard let window = glfwCreateWindow(800, 600, "Uniform Triangle Class", nil, nil) else {
      glfwTerminate()
      fatalError("Failed to create GLFW window.")
    }
    
    setupWindow(window: window)
    
    renderLoop(window: window)
    glfwTerminate()
  }
  
  static func setupOpenGLContext() {
    glfwInit()
    glfwWindowHint(GLFW_CONTEXT_VERSION_MAJOR, 4)
    glfwWindowHint(GLFW_CONTEXT_VERSION_MINOR, 1)
    glfwWindowHint(GLFW_OPENGL_PROFILE, GLFW_OPENGL_CORE_PROFILE)
    #if(os(macOS))
    glfwWindowHint(GLFW_OPENGL_FORWARD_COMPAT, GL_TRUE)
    #endif
  }
  
  static func setupWindow(window: OpaquePointer!) {
    glfwMakeContextCurrent(window)
    if gladLoadGLLoader(gladSwiftLoader) == 0 {
      fatalError("Failed to initialize GLAD")
    }
    glViewport(0, 0, 800, 600)
    glfwSetFramebufferSizeCallback(window, framebufferSizeCallback)
  }
  
  static func renderLoop(window: OpaquePointer!) {
    let shader = Shader(vertexShaderPath: "shader.vs", fragmentShaderPath: "shader.fs")
    
    // MARK: VBO & VAO.
    var VBO: GLuint = 0
    var VAO: GLuint = 0
    glad_glGenVertexArrays(1, &VAO)
    glGenBuffers(1, &VBO)
    glad_glBindVertexArray(VAO)
    print("VBO: \(VBO), VAO: \(VAO)")
    glBindBuffer(GLenum(GL_ARRAY_BUFFER), VBO)
    glBufferData(
      GLenum(GL_ARRAY_BUFFER),
      vertices.count * MemoryLayout<Float>.stride,
      vertices,
      GLenum(GL_STATIC_DRAW)
    )
    
    // Position attribute.
    glVertexAttribPointer(
      0,
      3,
      GLenum(GL_FLOAT),
      GLboolean(GLenum(GL_FALSE)),
      GLsizei(6 * MemoryLayout<Float>.stride),
      nil
    )
    glEnableVertexAttribArray(0)
    
    // Color attribute.
    glVertexAttribPointer(
      1,
      3,
      GLenum(GL_FLOAT),
      GLboolean(GLenum(GL_FALSE)),
      GLsizei(6 * MemoryLayout<Float>.stride),
      UnsafeRawPointer(bitPattern: 3 * MemoryLayout<Float>.stride)
    )
    glEnableVertexAttribArray(1)
    glBindBuffer(GLenum(GL_ARRAY_BUFFER), 0)
    
    if drawAsWireframe {
      glPolygonMode(GLenum(GL_FRONT_AND_BACK), GLenum(GL_LINE))
    }
    
    while((glfwWindowShouldClose(window) == GLFW_FALSE)) {
      // Input.
      processInput(window: window)
      
      // Rendering commands here.
      // MARK: Background Clear.
      glClearColor(0.9, 0.9, 0.9, 1.0)
      glClear(GLbitfield(GL_COLOR_BUFFER_BIT))
      
      let timeValue = glfwGetTime()
      let redValue = (sin(timeValue) / 2.0) + 0.5
      shader.use()
      shader.setFloat(name: "uRed", value: Float(redValue))
      
      glad_glBindVertexArray(VAO)
      glDrawArrays(GLenum(GL_TRIANGLES), 0, 3)
      
      // Check and call events and swap the buffers.
      glfwSwapBuffers(window)
      glfwPollEvents()
    }
    
    glad_glDeleteVertexArrays(1, &VAO);
    glDeleteBuffers(1, &VBO);
  }
}
