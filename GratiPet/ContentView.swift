//
//  ContentView.swift
//  GratiPet
//
//  Created by Ino Yang Popper on 9/5/25.
//

import ConfettiSwiftUI
import SwiftUI
import SwiftData

struct ContentView: View {
    // only for debug
    @State private var showDebug = false
    @State private var showTunerBar = false
    @State private var tunedPoints: Double = 0
    
    // only for debug
    private var metrics: Metrics {
        let base = Metrics.compute(from: entries)
        return showTunerBar ? base.withOverriddenPoints(Int(tunedPoints)) : base
    }
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Query(sort: \Entry.createdDate, order: .reverse) private var entries: [Entry]
    @State private var presenting: EntryType? = nil
    
    @State private var quote: Quote?
    @State private var showQuotePopup = false
    @State private var showThunder = false
    @State private var confettiCounter = 0
    @State private var thunderCounter = 0
    
    @ScaledMetric(relativeTo: .headline) private var iconReserve: CGFloat = 36
    
    private var wrap: Bool { dynamicTypeSize > .large }
    private let actionShape = RoundedRectangle(cornerRadius: 12, style: .continuous)
    // resume this code before shipping, this replace line 18
    // private var metrics: Metrics { Metrics.compute(from: entries)}
    
    // When text is very large, allow scrolling; otherwise keep everything fixed
    private var needsScroll: Bool { dynamicTypeSize > .xxLarge }
    
    private var isSmallPhone: Bool { UIScreen.main.bounds.height < 700 }
    
    func triggerThunder(bursts: Int = 3, spacing: Double = 0.22, duration: Double = 2.2) {
        withAnimation(.easeIn(duration: 0.1)) { showThunder = true }
        
        // Fire several trigger ticks while the overlay is mounted
        for i in 0..<bursts {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * spacing) {
                thunderCounter += 1
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            withAnimation(.easeOut(duration: 0.3)) { showThunder = false }
        }
    }
    
    private func ActionRow(title: String, systemImage: String) -> some View {
        ZStack {
            Text(title)
                .font(.headline)
                .lineLimit(wrap ? 3 : 1)
                .fixedSize(horizontal: false, vertical: wrap)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 44)
                .padding(.leading, iconReserve)
                .layoutPriority(1)
            
            HStack {
                Image(systemName: systemImage)
                    .font(.headline)
                    .imageScale(.small)
                Spacer()
            }
            .padding(.horizontal)
        }
        .frame(maxWidth: .infinity, minHeight: 44)
        .contentShape(Rectangle())
    }
    
    
    var body: some View {
        NavigationStack {
            ZStack {
                // layer 1: original content
                content
                
                // layer 2: invisible view at the top for confetti
                    .overlay(alignment: .top) {
                        Color.clear
                            .frame(height: 400)
                            .confettiCannon(
                                trigger: $confettiCounter,
                                num: 50,
                                colors: [.blue, .green, .orange, .purple, .yellow],
                                confettiSize: 15,
                                rainHeight: 200,
                                openingAngle: .degrees(160),
                                closingAngle: .degrees(120),
                                radius: 300,
                                hapticFeedback: true
                            )
                            .allowsHitTesting(false)
                    }
            }
            .overlay {
                if showThunder {
                    ThunderOverlay(trigger: thunderCounter)
                        .transition(.opacity)
                        .allowsHitTesting(false)
                        .zIndex(2)
                        .sensoryFeedback(.impact(weight: .heavy, intensity: 0.9), trigger: thunderCounter)
                }
            }
        }
        .task { quote = await Quote.fetch() }
        .sheet(item: $presenting) { kind in
            AddEntrySheet(type: kind) { text in
                modelContext.insert(Entry(type: kind, text: text))
                try? modelContext.save()
                
                presenting = nil
                
                if kind == .gratitude {
                    ConfettiSoundPlayer.shared.play()
                    confettiCounter += 1
                } else if kind == .complaint {
                    ThunderSoundPlayer.shared.play()
                    triggerThunder()
                }
            }
            .presentationDetents([.height(260), .medium])
        }
        // Start/stop ambient thunder loop based on weather
        .onChange(of: metrics.weather, initial: true) { oldW, newW in
            if newW == .thunder {
                ThunderRainSoundPlayer.shared.play(volume: 0.6, loop: true)
            } else {
                ThunderRainSoundPlayer.shared.stop()
            }
        }

        // Angelic sting on ecstatic enter / stop on leave
        .onChange(of: metrics.mood, initial: true) { oldMood, newMood in
            if newMood == .ecstatic, oldMood != .ecstatic {
                AngelicSoundPlayer.shared.play(volume: 0.9)
            } else if oldMood == .ecstatic, newMood != .ecstatic {
                AngelicSoundPlayer.shared.stop()
            }
        }

        // Safety: kill all when view goes away
        .onDisappear {
            ThunderRainSoundPlayer.shared.stop()
            AngelicSoundPlayer.shared.stop()
        }
        .overlay {
            if showQuotePopup {
                ZStack(alignment: .topTrailing) {
                    // background block that dismisses view on tap
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation {
                                showQuotePopup = false
                            }
                        }
                    ScrollView {
                        if let quote {
                            QuoteView(quote: quote)
                                .padding(.horizontal)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity)
                                .accessibilityElement(children: .combine)
                        }
                    }
                    .padding(.vertical, 60)
                    .padding(.horizontal, 20)
                    
                    // close button
                    Button {
                        withAnimation {
                            showQuotePopup = false
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundStyle(.white.opacity(0.7), .black.opacity(0.4))
                    }
                    .padding() // Adds space from the corner
                }
                .transition(.opacity.animation(.easeOut))
            }
        }
        
        // debug points slider
        .safeAreaInset(edge: .bottom) {
            if showTunerBar {
                HStack(spacing: 10) {
                    Text("Points \(Int(tunedPoints))")
                        .font(.caption.monospacedDigit())

                    Slider(value: $tunedPoints, in: -6...6, step: 1)

                    Button {
                        showTunerBar = false
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .imageScale(.medium)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial, in: Capsule())
                .padding(.top, 6)
                .padding(.horizontal)
            }
        }
    }
    
    // MARK: - Conditional root
    @ViewBuilder
    private var content: some View {
        if dynamicTypeSize <= .xxLarge {
            // Quote pinned
            ZStack {
                WeatherBackground(state: metrics.weather, topOffset: isSmallPhone ? -60 : -6)
                    .ignoresSafeArea()
                
                Group {
                    if needsScroll {
                        ScrollView { mainContent.padding(.bottom, 16) }
                    } else {
                        mainContent
                    }
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 8) {
                // hide on SE user
                if let quote, !isSmallPhone {
                    QuoteView(quote: quote)
                        .padding(.horizontal)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                        .accessibilityElement(children: .combine)
                }
            }
            
            // Keep a tiny spacer only if NO quote is shown
            .safeAreaInset(edge: .bottom) {
                Color.clear.frame(height: (quote == nil || isSmallPhone) ? 8 : 0)
            }
        } else {
            // Quote scrolls
            ZStack {
                WeatherBackground(state: metrics.weather)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 16) {
                        mainContent
                        if let quote, !isSmallPhone {
                            QuoteView(quote: quote)
                                .padding(.horizontal)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity)
                                .accessibilityElement(children: .combine)
                        }
                    }
                    .padding(.bottom, 16)
                }
            }
        }
    }
    
    // MARK: - Main content
    private var mainContent: some View {
        VStack(spacing: 5) {
            // Top card: Balance + Streat
            VStack(spacing: 6) {
                Text(metrics.petStatus.rawValue)
                    .font(.title3.weight(.semibold))
                    .accessibilityLabel("Pet Satus: \(metrics.petStatus.rawValue)")
                    .lineLimit(nil)
                    .minimumScaleFactor(1.0)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel("Pet Satus: \(metrics.petStatus.rawValue)")
                
                Text("Gratitude streak: \(metrics.streakDays) day\(metrics.streakDays == 1 ? "" : "s")")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel("Gratitude streak: \(metrics.streakDays) day\(metrics.streakDays == 1 ? "" : "s")")
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 36, style: .continuous))
            .padding(.horizontal)
            .accessibilityElement(children: .combine)
            .contentShape(RoundedRectangle(cornerRadius: 36, style: .continuous))
            .onLongPressGesture(minimumDuration: 0.5) {
                tunedPoints = Double(Metrics.compute(from: entries).points)
                showTunerBar = true
            }
            .onTapGesture(count: 10) { showDebug = true }
            .navigationDestination(isPresented: $showDebug) {
                DebugView(metrics: metrics, entries: entries)
            }
        
            // Status card: Mood + Weather
            VStack(alignment: .leading, spacing: 12) {
                
                // dynamic layout instead of HStack or VStack
                let layout = dynamicTypeSize > .xxxLarge ?
                AnyLayout(VStackLayout(alignment: .center, spacing: 18)) :
                AnyLayout(HStackLayout(alignment: .center, spacing: 18))
                
                layout {
                    Chip(text: metrics.mood.description)
                    Chip(text: metrics.weather.description)
                }
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .padding(.horizontal)
            .padding(.top)
            
            // Blob or Tombstone
            let blobSize = min(
                max(CGFloat(180),
                    UIScreen.main.bounds.height * (dynamicTypeSize >= .xxxLarge ? 0.28 : 0.36)),
                UIScreen.main.bounds.width * 0.9
            )
            
            ZStack {
                if metrics.mood == .zombie {
                    TombstoneView()
                        .frame(width: blobSize, height: blobSize)
                        .scaleEffect(0.94)
                        .padding(.bottom, 60)
                } else {
                    BlobPet(mood: metrics.mood)
                        .frame(width: blobSize, height: blobSize)
                        .scaleEffect(0.94)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            
            // Actions
            VStack(spacing: 8) {
                
                // "Add Gratitude" Button
                Button {
                    var tx = Transaction()
                    tx.disablesAnimations = true
                    withTransaction(tx) { presenting = .gratitude }
                } label: {
                    ActionRow(title: "Feed Pet Gratitude", systemImage: "heart.fill")
                }
                .buttonStyle(.plain)
                .contentShape(actionShape)
                .background(Color(.systemGray6).opacity(0.7), in: actionShape)
                .clipShape(actionShape)
                
                // "Add Complaint" Button
                Button {
                    var tx = Transaction()
                    tx.disablesAnimations = true
                    withTransaction(tx) { presenting = .complaint }
                } label: {
                    ActionRow(title: "Feed Pet Complaint", systemImage: "cloud.rain.fill")
                }
                .buttonStyle(.plain)
                .contentShape(actionShape)
                .background(Color(.systemGray6).opacity(0.7), in: actionShape)
                .clipShape(actionShape)
                
                // "View History" Button
                NavigationLink {
                    EntryHistoryView()
                } label: {
                    ActionRow(title: "View History", systemImage: "clock.arrow.circlepath")
                }
                .buttonStyle(.plain)
                .contentShape(actionShape)
                .background(Color(.systemGray6).opacity(0.7), in: actionShape)
                .clipShape(actionShape)
                
                // "Inspiration of the Day" Button
                if isSmallPhone {
                    Button {
                        showQuotePopup = true
                    } label: {
                        ActionRow(title: "Inspiration of the Day", systemImage: "sparkles")
                            .font(.subheadline)
                            .foregroundColor(.primary)
                    }
                    .buttonStyle(.plain)
                    .contentShape(actionShape)
                    .background(Color(.systemGray6).opacity(0.7), in: actionShape)
                    .clipShape(actionShape)
                }
            }
            .padding(.horizontal)
        }
        .padding(.top, isSmallPhone ? 28 : (dynamicTypeSize > .xxLarge ? 40 : 64))
    }
}

// "Chip" view wraps text and works with dynamic layout
private struct Chip: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.callout)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .background(.thinMaterial, in: Capsule())
            .containerShape(Capsule())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(text)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Entry.self, inMemory: true)
}
