//
//  LabLog.swift
//  iOSInterviewLab
//
//  Swift Demo 的统一日志入口。
//
//  面试名词：
//  - 日志归属：日志页按源文件名匹配 Demo 类名（.m / .swift）。
//  - #file：编译期源文件路径，作为默认参数在调用点求值。
//
//  维护要点：
//  - Demo 文件名必须与类名一致，页面才能收到该 Demo 的日志。
//

import Foundation

@inline(__always)
func LLog(_ message: String, file: String = #file) {
    // 传入的是调用点的 #file；LabLogCenter 会同时写控制台并推送给日志页。
    LabLogCenter.shared().logMessage(message, sourceFile: file)
}
