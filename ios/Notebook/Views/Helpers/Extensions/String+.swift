//
//  String+.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 02/06/2021.
//

import Foundation

extension String {

    var words: [String] {
        let inputRange = CFRangeMake(0, utf16.count)
        let flag = UInt(kCFStringTokenizerUnitWord)
        let locale = CFLocaleCopyCurrent()
        let tokenizer = CFStringTokenizerCreate(kCFAllocatorDefault, self as CFString, inputRange, flag, locale)
        var tokenType = CFStringTokenizerAdvanceToNextToken(tokenizer)
        var tokens : [String] = []

        while tokenType != []
        {
            let currentTokenRange = CFStringTokenizerGetCurrentTokenRange(tokenizer)
            let substring = substringWithRange(aRange: currentTokenRange)
            tokens.append(substring)
            tokenType = CFStringTokenizerAdvanceToNextToken(tokenizer)
        }

        return tokens
    }

    func substringWithRange(aRange : CFRange) -> String {
        let nsrange = NSMakeRange(aRange.location, aRange.length)
        return (self as NSString).substring(with: nsrange)
    }
}

extension String {
    static let personCropCircle = "person.crop.circle"
    static let magnifyingglass = "magnifyingglass"
    static let bell = "bell"
    static let person = "person"
    static let envelope = "envelope"
    static let plus = "plus"
    static let personCropCircleFill = "person.crop.circle.fill"
    static let multiply = "multiply"
}
