import SummaKit
import SwiftUI

/// Where the reader is inside the Map tab. Today's question screen sits on top
/// at launch, with the treatise and the cathedral wall one tap back each.
enum MapScreen {
    case wall, treatise, today
}

struct MapTab: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        switch model.mapScreen {
        case .wall: MapWallView()
        case .treatise: TreatiseView()
        case .today: TodayView()
        }
    }
}

// MARK: The cathedral wall

/// The whole Summa as a cathedral wall: one window per treatise, Part I at the
/// bottom. Only the Treatise on Happiness has lessons in v1.
struct MapWallView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let progress = model.treatiseProgress
        VStack(spacing: 0) {
            TilePattern(color: Theme.green, tile: 22).frame(height: 22).clipped()
            ZStack(alignment: .topTrailing) {
                Text("Summa Theologiae")
                    .font(Theme.display(30))
                    .dynamicTypeSize(...DynamicTypeSize.large)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 14)
                    .accessibilityAddTraits(.isHeader)
                Button {
                    model.showingSettings = true
                } label: {
                    PersonIcon().stroke(Theme.green, lineWidth: 1.5)
                        .frame(width: 26, height: 26)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("settingsButton")
                .accessibilityLabel("Settings")
                .padding(.trailing, 12)
                .padding(.top, 8)
            }
            VStack(spacing: 6) {
                HStack {
                    Text("\(Int((progress * 100).rounded()))% of this treatise read")
                    Spacer()
                }
                .font(Theme.serif(13, weight: .semibold))
                .accessibilityIdentifier("mapProgress")
                ZStack(alignment: .leading) {
                    // Stretch the green from the left edge to the part that is read.
                    Theme.green.scaleEffect(x: progress, anchor: .leading)
                    Rectangle().strokeBorder(Theme.green, lineWidth: 1.5)
                }
                .frame(height: 12)
                .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.pagePadding)
            .padding(.top, 12)

            CathedralWall(currentIsDone: progress >= 1)
                .aspectRatio(342.0 / 470.0, contentMode: .fit)
                .padding(.horizontal, Theme.pagePadding)
                .padding(.top, 10)
                .layoutPriority(-1)

            HStack(alignment: .bottom, spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(progress >= 1 ? "Read" : "Now reading").summaLabel(tracking: 1.7)
                    Text(model.treatise?.title ?? "").font(Theme.display(22))
                    if let treatise = model.treatise {
                        Text("Questions \(treatise.firstQuestion) to \(treatise.lastQuestion)")
                            .font(Theme.serif(13))
                    }
                }
                Spacer()
                Button {
                    model.mapScreen = .treatise
                } label: {
                    Text("Open")
                        .font(Theme.display(20))
                        .dynamicTypeSize(...DynamicTypeSize.large)
                        .foregroundStyle(Theme.eggshell)
                        .padding(.top, 10)
                        .frame(width: 96, height: 52)
                        .background(
                            UnevenRoundedRectangle(
                                topLeadingRadius: 48, bottomLeadingRadius: 2,
                                bottomTrailingRadius: 2, topTrailingRadius: 48
                            )
                            .fill(Theme.green)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("openTreatise")
            }
            .padding(.horizontal, Theme.pagePadding)
            .padding(.top, 8)
            .padding(.bottom, 10)
            Spacer(minLength: 0)
            SummaTabBar()
        }
        .foregroundStyle(Theme.text)
        .background(Theme.eggshell.ignoresSafeArea())
    }
}

/// The wall drawing, in the design's 342 by 470 box.
private struct CathedralWall: View {
    /// True once every article of the current treatise is read.
    let currentIsDone: Bool

    private struct Row {
        let label: String
        let count: Int
        let width: CGFloat
        let firstX: CGFloat
        let step: CGFloat
        let y: CGFloat
    }

    // Top to bottom, as drawn: Part III has 7 treatises, II-II 9, I-II 9, I 8.
    private let rows = [
        Row(label: "PART III", count: 7, width: 22, firstX: 79, step: 27, y: 99),
        Row(label: "PART II-II", count: 9, width: 26, firstX: 26, step: 33, y: 194),
        Row(label: "PART I-II", count: 9, width: 26, firstX: 26, step: 33, y: 289),
        Row(label: "PART I", count: 8, width: 30, firstX: 23, step: 38, y: 384),
    ]
    /// The Treatise on Happiness opens Part I-II.
    private let currentRow = 2
    private let currentSlot = 0

    var body: some View {
        Canvas { context, size in
            let scale = min(size.width / 342, size.height / 470)
            context.scaleBy(x: scale, y: scale)
            let ink = GraphicsContext.Shading.color(Theme.text)

            var outer = Path()
            outer.move(to: CGPoint(x: 1, y: 469))
            outer.addLine(to: CGPoint(x: 1, y: 190))
            outer.addQuadCurve(to: CGPoint(x: 171, y: 6), control: CGPoint(x: 30, y: 60))
            outer.addQuadCurve(to: CGPoint(x: 341, y: 190), control: CGPoint(x: 312, y: 60))
            outer.addLine(to: CGPoint(x: 341, y: 469))
            outer.closeSubpath()
            context.stroke(outer, with: ink, lineWidth: 3)

            var inner = Path()
            inner.move(to: CGPoint(x: 11, y: 469))
            inner.addLine(to: CGPoint(x: 11, y: 193))
            inner.addQuadCurve(to: CGPoint(x: 171, y: 24), control: CGPoint(x: 38, y: 72))
            inner.addQuadCurve(to: CGPoint(x: 331, y: 193), control: CGPoint(x: 304, y: 72))
            inner.addLine(to: CGPoint(x: 331, y: 469))
            context.stroke(inner, with: ink, lineWidth: 1)

            context.stroke(Path(ellipseIn: CGRect(x: 156, y: 41, width: 30, height: 30)), with: ink, lineWidth: 1.5)
            var star = Path()
            let starPoints: [CGPoint] = [
                CGPoint(x: 171, y: 43), CGPoint(x: 174.5, y: 52.5), CGPoint(x: 184, y: 56), CGPoint(x: 174.5, y: 59.5),
                CGPoint(x: 171, y: 69), CGPoint(x: 167.5, y: 59.5), CGPoint(x: 158, y: 56), CGPoint(x: 167.5, y: 52.5),
            ]
            star.addLines(starPoints)
            star.closeSubpath()
            context.stroke(star, with: ink, lineWidth: 1.25)

            for (rowIndex, row) in rows.enumerated() {
                let label = Text(row.label)
                    .font(Theme.serif(11, weight: .semibold))
                    .tracking(1.5)
                    .foregroundStyle(Theme.green)
                context.draw(label, at: CGPoint(x: 171, y: row.y - 10))
                for slot in 0..<row.count {
                    let x = row.firstX + CGFloat(slot) * row.step
                    let window = Self.window(width: row.width).offsetBy(dx: x, dy: row.y)
                    if rowIndex == currentRow && slot == currentSlot {
                        if currentIsDone {
                            context.fill(window, with: .color(Color(hex: 0xF4B942)))
                            context.stroke(window, with: ink, lineWidth: 1.5)
                        } else {
                            context.fill(window, with: .color(Theme.green))
                            context.stroke(window, with: .color(Theme.green), lineWidth: 3)
                            var cross = Path()
                            cross.move(to: CGPoint(x: x + row.width / 2, y: row.y + 11))
                            cross.addLine(to: CGPoint(x: x + row.width / 2, y: row.y + 70))
                            cross.move(to: CGPoint(x: x + 4, y: row.y + 33))
                            cross.addLine(to: CGPoint(x: x + row.width - 4, y: row.y + 33))
                            context.stroke(cross, with: .color(Theme.eggshell), lineWidth: 1.5)
                        }
                    } else {
                        context.stroke(window, with: ink, lineWidth: 1.25)
                    }
                }
            }
        }
        .accessibilityElement()
        .accessibilityLabel(
            "Cathedral wall with one window for each treatise. The Treatise on Happiness, in Part I-II, is "
                + (currentIsDone ? "read." : "the one you are reading.") + " The other windows are not open yet."
        )
    }

    /// A pointed-arch window 76 units tall.
    private static func window(width: CGFloat) -> Path {
        let shoulder = width * 0.58
        var path = Path()
        path.move(to: CGPoint(x: 0, y: 76))
        path.addLine(to: CGPoint(x: 0, y: shoulder))
        path.addQuadCurve(to: CGPoint(x: width / 2, y: 0), control: CGPoint(x: 0, y: shoulder * 0.3))
        path.addQuadCurve(to: CGPoint(x: width, y: shoulder), control: CGPoint(x: width, y: shoulder * 0.3))
        path.addLine(to: CGPoint(x: width, y: 76))
        path.closeSubpath()
        return path
    }
}

private struct PersonIcon: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width, rect.height) / 26
        var path = Path()
        path.addEllipse(in: CGRect(x: 1, y: 1, width: 24, height: 24))
        path.addEllipse(in: CGRect(x: 9, y: 6.5, width: 8, height: 8))
        path.move(to: CGPoint(x: 5.5, y: 22))
        path.addCurve(to: CGPoint(x: 13, y: 16), control1: CGPoint(x: 6.5, y: 17.5), control2: CGPoint(x: 9.5, y: 16))
        path.addCurve(to: CGPoint(x: 20.5, y: 22), control1: CGPoint(x: 16.5, y: 16), control2: CGPoint(x: 19.5, y: 17.5))
        return path.applying(CGAffineTransform(scaleX: scale, y: scale))
    }
}

// MARK: One treatise

struct TreatiseView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let treatise = model.treatise
        let questions = model.treatiseQuestions
        let done = questions.filter { model.status(of: $0) == .read }.count
        VStack(spacing: 0) {
            HStack {
                BackLink(title: "Map") { model.mapScreen = .wall }
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.top, 6)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .bottom, spacing: 20) {
                        TreatiseWindow(statuses: questions.map { model.status(of: $0) })
                            .frame(width: 72, height: 117)
                        VStack(alignment: .leading, spacing: 8) {
                            if let treatise {
                                LocationLine(parts: ["Part \(treatise.partID)", "Treatise"])
                                Text(treatise.title.replacingOccurrences(of: "Treatise on ", with: ""))
                                    .font(Theme.display(40))
                                    .minimumScaleFactor(0.7)
                                    .lineLimit(2)
                                    .accessibilityAddTraits(.isHeader)
                                Text("Questions \(treatise.firstQuestion) to \(treatise.lastQuestion)")
                                    .font(Theme.serif(14))
                                    .foregroundStyle(Theme.quiet)
                            }
                        }
                    }
                    .padding(.top, 10)
                    SectionLabel(title: "Questions", trailing: "\(done) of \(questions.count) read")
                        .padding(.top, 24)
                    ForEach(questions) { question in
                        let isToday = model.currentArticle?.questionID == question.id && model.currentArticle != nil
                        Button {
                            if isToday {
                                model.mapScreen = .today
                            } else {
                                // Other questions open in the Book. Only lessons count.
                                model.bookPath = [.question(question.id)]
                                model.tab = .book
                            }
                        } label: {
                            questionRow(question, isToday: isToday)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("treatiseQuestion-\(question.id)")
                    }
                }
                .padding(.horizontal, Theme.pagePadding)
                .padding(.bottom, 16)
            }
            SummaTabBar()
        }
        .foregroundStyle(Theme.text)
        .background(Theme.eggshell.ignoresSafeArea())
    }

    private func questionRow(_ question: Question, isToday: Bool) -> some View {
        let read = model.finishedNumbers(in: question).count
        return HStack(spacing: 12) {
            Text("\(question.number)")
                .font(Theme.display(22))
                .foregroundStyle(Theme.green)
                .frame(width: 28, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(question.title)
                    .font(Theme.serif(17, weight: isToday ? .semibold : .regular))
                    .multilineTextAlignment(.leading)
                if isToday {
                    Text(model.isDoneToday ? "Next" : "Today")
                        .font(Theme.serif(13, weight: .semibold))
                        .foregroundStyle(Theme.green)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(read > 0 ? "\(read) of \(question.articleCount)" : "\(question.articleCount) articles")
                .font(Theme.serif(13))
                .foregroundStyle(Theme.quiet)
            StatusDiamond(status: model.status(of: question))
        }
        .padding(.vertical, 8)
        .frame(minHeight: isToday ? 64 : 52)
        .overlay(alignment: .bottom) { Theme.hairline.frame(height: 1) }
        .contentShape(Rectangle())
    }
}

/// The treatise's window, with one pane per question. A pane fills in when its
/// question is done, and is half filled while it is in progress.
private struct TreatiseWindow: View {
    let statuses: [ReadStatus]

    var body: some View {
        Canvas { context, size in
            context.scaleBy(x: size.width / 64, y: size.height / 104)
            var arch = Path()
            arch.move(to: CGPoint(x: 2, y: 102))
            arch.addLine(to: CGPoint(x: 2, y: 36))
            arch.addCurve(to: CGPoint(x: 32, y: 3), control1: CGPoint(x: 2, y: 20), control2: CGPoint(x: 16, y: 9))
            arch.addCurve(to: CGPoint(x: 62, y: 36), control1: CGPoint(x: 48, y: 9), control2: CGPoint(x: 62, y: 20))
            arch.addLine(to: CGPoint(x: 62, y: 102))
            arch.closeSubpath()
            context.fill(arch, with: .color(Theme.lightEggshell))

            let count = max(1, statuses.count)
            let columns = min(5, count)
            let rows = Int((Double(count) / Double(columns)).rounded(.up))
            let paneWidth = 60.0 / CGFloat(columns)
            let paneHeight = 99.0 / CGFloat(rows)
            var panes = context
            panes.clip(to: arch)
            var lines = Path()
            for (index, status) in statuses.enumerated() {
                // Panes fill from the bottom row up, left to right.
                let row = rows - 1 - index / columns
                let column = index % columns
                let rect = CGRect(
                    x: 2 + CGFloat(column) * paneWidth, y: 3 + CGFloat(row) * paneHeight,
                    width: paneWidth, height: paneHeight
                )
                switch status {
                case .read: panes.fill(Path(rect), with: .color(Theme.green))
                case .inProgress: panes.fill(Path(rect), with: .color(Theme.green.opacity(0.35)))
                case .notRead: break
                }
            }
            for column in 1..<columns {
                lines.move(to: CGPoint(x: 2 + CGFloat(column) * paneWidth, y: 0))
                lines.addLine(to: CGPoint(x: 2 + CGFloat(column) * paneWidth, y: 104))
            }
            for row in 1..<max(rows, 1) {
                lines.move(to: CGPoint(x: 0, y: 3 + CGFloat(row) * paneHeight))
                lines.addLine(to: CGPoint(x: 64, y: 3 + CGFloat(row) * paneHeight))
            }
            panes.stroke(lines, with: .color(Theme.green), lineWidth: 1)
            context.stroke(arch, with: .color(Theme.green), style: StrokeStyle(lineWidth: 2.5, lineJoin: .round))
        }
        .accessibilityElement()
        .accessibilityLabel(
            "This treatise's window, with one pane for each of its \(statuses.count) questions. "
                + "\(statuses.filter { $0 == .read }.count) are read."
        )
    }
}
