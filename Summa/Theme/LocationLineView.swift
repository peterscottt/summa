import SwiftUI

/// "Part I-II ◆ Question 1 ◆ Article 2" in green uppercase.
struct LocationLineView: View {
    let parts: [String]
    var color: Color = Theme.green

    var body: some View {
        HStack(spacing: 9) {
            ForEach(0..<parts.count, id: \.self) { index in
                let part = parts[index]
                if index > 0 {
                    Diamond().fill(color).frame(width: 7, height: 7)
                }
                Text(part).summaLabel(color: color)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(parts.joined(separator: ", "))
    }
}

#Preview {
    LocationLineView(parts: ["Part I-II", "Question 1", "Article 2"])
}
