import Foundation
// Liest Zeilen von stdin, gibt sie mit Regel aus (eine Zeile je Eingabe).
while let line = readLine() { print(DictationPunctuation.apply(line)) }
