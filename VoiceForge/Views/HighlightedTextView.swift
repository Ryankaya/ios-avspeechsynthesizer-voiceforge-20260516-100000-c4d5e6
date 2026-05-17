import SwiftUI
import UIKit

struct HighlightedTextView: UIViewRepresentable {
    let text: String
    let highlightedRange: NSRange?

    func makeUIView(context: Context) -> UITextView {
        let tv = UITextView()
        tv.isEditable = false
        tv.isScrollEnabled = true
        tv.backgroundColor = .clear
        tv.font = UIFont.preferredFont(forTextStyle: .body)
        tv.textContainerInset = UIEdgeInsets(top: 12, left: 8, bottom: 12, right: 8)
        return tv
    }

    func updateUIView(_ textView: UITextView, context: Context) {
        let nsText = text as NSString
        let fullRange = NSRange(location: 0, length: nsText.length)
        let attributed = NSMutableAttributedString(string: text)

        attributed.addAttributes([
            .font: UIFont.preferredFont(forTextStyle: .body),
            .foregroundColor: UIColor.label
        ], range: fullRange)

        if let range = highlightedRange,
           range.location != NSNotFound,
           range.location + range.length <= nsText.length {
            attributed.addAttributes([
                .backgroundColor: UIColor.systemPurple.withAlphaComponent(0.25),
                .foregroundColor: UIColor.systemPurple
            ], range: range)
        }

        textView.attributedText = attributed

        if let range = highlightedRange, range.location != NSNotFound {
            textView.scrollRangeToVisible(range)
        }
    }
}
