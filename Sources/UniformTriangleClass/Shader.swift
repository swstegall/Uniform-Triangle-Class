//
//  Shader.swift
//  UniformTriangleClass
//
//  Created by Samuel Stegall on 8/25/25.
//

@preconcurrency import CGLAD
import CGLFW
import Foundation

class Shader {
  private var ID: GLuint
  
  init(vertexShaderPath: String, fragmentShaderPath: String) {
    self.ID = 0
    compileShaders(
      vertexShaderPath: vertexShaderPath,
      fragmentShaderPath: fragmentShaderPath
    )
  }
  
  deinit {
    glDeleteProgram(ID)
  }
  
  private func loadVertexShader(vertexShaderPath: String) -> GLuint {
    do {
      let url = Bundle.module.url(forResource: vertexShaderPath, withExtension: nil)!
      let contents = try String(contentsOf: url, encoding: .utf8)
      let vertexShader: GLuint = glCreateShader(GLenum(GL_VERTEX_SHADER))
      contents.withCString { ptr in
        var cStringPtr: UnsafePointer<GLchar>? = UnsafePointer(ptr)
        glShaderSource(vertexShader, 1, &cStringPtr, nil)
      }
      glCompileShader(vertexShader)
      var status: GLint = 0
      glGetShaderiv(vertexShader, GLenum(GL_COMPILE_STATUS), &status)
      if status == GL_FALSE {
        var logLength: GLint = 0
        glGetShaderiv(vertexShader, GLenum(GL_INFO_LOG_LENGTH), &logLength)
        var log = [GLchar](repeating: 0, count: Int(logLength))
        glGetShaderInfoLog(vertexShader, logLength, nil, &log)
        print("Vertex shader compile error: \(String(cString: log))")
      }
      return vertexShader
    } catch {
      fatalError("Failed to load vertex shader!")
    }
  }
  
  private func loadFragmentShader(fragmentShaderPath: String) -> GLuint {
    do {
      let url = Bundle.module.url(forResource: fragmentShaderPath, withExtension: nil)!
      let contents = try String(contentsOf: url, encoding: .utf8)
      let fragmentShader: GLuint = glCreateShader(GLenum(GL_FRAGMENT_SHADER))
      contents.withCString { ptr in
        var cStringPtr: UnsafePointer<GLchar>? = UnsafePointer(ptr)
        glShaderSource(fragmentShader, 1, &cStringPtr, nil)
      }
      glCompileShader(fragmentShader)
      var status: GLint = 0
      glGetShaderiv(fragmentShader, GLenum(GL_COMPILE_STATUS), &status)
      if status == GL_FALSE {
        var logLength: GLint = 0
        glGetShaderiv(fragmentShader, GLenum(GL_INFO_LOG_LENGTH), &logLength)
        var log = [GLchar](repeating: 0, count: Int(logLength))
        glGetShaderInfoLog(fragmentShader, logLength, nil, &log)
        print("Fragment shader compile error: \(String(cString: log))")
      }
      return fragmentShader
    } catch {
      fatalError("Failed to load fragment shader!")
    }
  }
  
  private func compileShaders(vertexShaderPath: String, fragmentShaderPath: String) {
    var success: GLint = 0
    ID = glCreateProgram()
    let vertexShader = loadVertexShader(vertexShaderPath: vertexShaderPath)
    let fragmentShader = loadFragmentShader(fragmentShaderPath: fragmentShaderPath)
    glAttachShader(ID, vertexShader)
    glAttachShader(ID, fragmentShader)
    glLinkProgram(ID)
    glGetProgramiv(ID, GLenum(GL_LINK_STATUS), &success)
    if success == GL_FALSE {
      var log = [GLchar](repeating: 0, count: 512)
      glGetProgramInfoLog(ID, 512, nil, &log)
      print("Shader program linking error: \(String(cString: log))")
    }
    glDeleteShader(vertexShader)
    glDeleteShader(fragmentShader)
  }
  
  func use() {
    glad_glUseProgram(self.ID)
  }
  
  func setBool(name: String, value: Bool) {
    let glValue: GLint = value ? GL_TRUE : GL_FALSE
    glUniform1i(glGetUniformLocation(ID, name), glValue)
  }
  
  func setInt(name: String, value: GLint) {
    glUniform1i(glGetUniformLocation(ID, name), value)
  }
  
  func setFloat(name: String, value: Float) {
    glUniform1f(glGetUniformLocation(ID, name), value)
  }
}
