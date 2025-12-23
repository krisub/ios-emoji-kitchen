//
//  ContentView.swift
//  Emoji Kitchen
//  krisub@
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = EmojiRepositoryViewModel()
    
    let mixedColumns = [
        GridItem(.adaptive(minimum: 70, maximum: 100), spacing: 12)
    ]
    
    let baseColumns = [
        GridItem(.adaptive(minimum: 45, maximum: 60), spacing: 10)
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                VStack(spacing: 0) {
                    headerSection
                    Divider().padding(.vertical, 8)
                    
                    TabView(selection: $viewModel.currentPage) {
                        allCombinationsPageView
                            .tag(BottomPageState.allMixed)

                        baseEmojiPickerPageView
                            .tag(BottomPageState.basePicker)

                        specificCombinationsPageView
                            .tag(BottomPageState.specificMixed)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .automatic))
                    .padding(.bottom, 20)
                }
                
                if viewModel.isLoading { loadingOverlay }
                if viewModel.showToast { toastOverlay }
            }
            .navigationTitle("Emoji Kitchen")
            .navigationBarTitleDisplayMode(.inline)
        }
        // TODO: adapt to color scheme (nil/.none?)
        .preferredColorScheme(.dark)
    }

    var headerSection: some View {
        VStack(spacing: 20) {
            HStack(spacing: 15) {
                VStack(spacing: 8) {
                    Text(viewModel.selectedLeft)
                        .font(.system(size: 55))
                        .frame(width: 70, height: 70)
                        .background(Color(uiColor: .tertiarySystemFill)).cornerRadius(12)
                    Button(action: { withAnimation { viewModel.randomizeLeftOnly() } }) {
                        diceIcon(color: .blue)
                    }
                }
                Image(systemName: "plus").font(.title2).foregroundColor(.gray)

                VStack(spacing: 8) {
                    Text(viewModel.selectedRight)
                        .font(.system(size: 55))
                        .frame(width: 70, height: 70)
                        .background(Color(uiColor: .tertiarySystemFill)).cornerRadius(12)
                    Button(action: { withAnimation { viewModel.randomizeRightOnly() } }) {
                        diceIcon(color: .orange)
                    }
                }
                Image(systemName: "equal").font(.title2).foregroundColor(.gray)

                VStack(spacing: 8) {
                    resultImageView(url: viewModel.selectedResultUrl, size: 70)
                        .background(Color(uiColor: .secondarySystemBackground)).cornerRadius(12)
                    Button(action: { viewModel.copyImageToClipboard() }) {
                        copyLabel
                    }
                }
            }
            .padding(.top, 10)
            
            HStack(spacing: 20) {
                Button(action: { withAnimation { viewModel.randomizeAll() } }) {
                    controlButtonLabel(text: "Randomize Both", color: .blue)
                }
                Button(action: { withAnimation { viewModel.clear() } }) {
                    controlButtonLabel(text: "Clear", color: .red.opacity(0.8))
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 15)
        .background(Color(uiColor: .secondarySystemBackground))
    }
    
    var allCombinationsPageView: some View {
        ScrollView {
            LazyVGrid(columns: mixedColumns, spacing: 12) {
                ForEach(viewModel.allCombinations) { item in
                    Button(action: {
                        withAnimation {
                            viewModel.updateSelection(left: item.leftBase, right: item.rightBase)
                        }
                    }) {
                        resultImageView(url: item.imageUrl, size: 60)
                            .mixedGridStyle()
                    }
                }
            }
            .padding()
        }
        .background(Color.black)
    }

    var baseEmojiPickerPageView: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 20, pinnedViews: [.sectionHeaders]) {
                ForEach(viewModel.categorizedBaseEmojis) { category in
                    if !category.emojis.isEmpty {
                        Section(header: sectionHeader(title: category.name)) {
                            LazyVGrid(columns: baseColumns, spacing: 15) {
                                ForEach(category.emojis, id: \.self) { emoji in
                                    Button(action: {
                                        viewModel.selectBaseEmojiFromPicker(emoji)
                                    }) {
                                        Text(emoji)
                                            .font(.system(size: 40))
                                            .frame(width: 50, height: 50)
                                            .background(Color(uiColor: .tertiarySystemFill))
                                            .cornerRadius(8)
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .padding(.vertical)
        }
        .background(Color.black)
    }
    
    var specificCombinationsPageView: some View {
        ScrollView {
            VStack(alignment: .leading) {
                HStack {
                    Text("Combinations for:")
                    Text(viewModel.selectedLeft).font(.title)
                }
                .font(.headline)
                .foregroundColor(.gray)
                .padding(.horizontal)
                .padding(.top)
                
                LazyVGrid(columns: mixedColumns, spacing: 12) {
                    ForEach(viewModel.specificCombinations) { item in
                        Button(action: {
                            withAnimation {
                                viewModel.updateSelection(left: item.leftBase, right: item.rightBase)
                            }
                        }) {
                            resultImageView(url: item.imageUrl, size: 60)
                                .mixedGridStyle()
                        }
                    }
                }
                .padding()
            }
        }
        .background(Color.black)
    }
    
    func sectionHeader(title: String) -> some View {
        Text(title)
            .font(.headline)
            .foregroundColor(.white)
            .padding(.vertical, 8)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(uiColor: .secondarySystemBackground).opacity(0.9))
    }

    func diceIcon(color: Color) -> some View {
        Image(systemName: "dice.fill")
            .font(.title2)
            .frame(width: 44, height: 44)
            .background(color.opacity(0.2))
            .foregroundColor(color)
            .clipShape(Circle())
    }
    
    var copyLabel: some View {
        Label("Copy", systemImage: "doc.on.doc")
            .font(.caption.bold())
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Capsule().strokeBorder(Color.white.opacity(0.3)))
            .foregroundColor(.white)
    }
    
    func controlButtonLabel(text: String, color: Color) -> some View {
        Text(text)
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(color)
            .foregroundColor(.white)
            .cornerRadius(12)
    }
    
    var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.7).ignoresSafeArea()
            VStack(spacing: 20) {
                ProgressView().scaleEffect(1.5).tint(.white)
                Text("Cooking up emojis...").font(.headline).foregroundColor(.white)
            }
        }
    }
    
    var toastOverlay: some View {
        VStack {
            Spacer()
            Text(viewModel.toastMessage)
                .padding()
                .background(.thinMaterial)
                .cornerRadius(10)
                .padding(.bottom, 50)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        }
        .zIndex(100)
    }
    
    func resultImageView(url: URL?, size: CGFloat) -> some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .empty: ProgressView().frame(width: size, height: size)
            case .success(let image): image.resizable().aspectRatio(contentMode: .fit).frame(width: size, height: size)
            case .failure: Image(systemName: "questionmark.circle").resizable().padding(10).frame(width: size, height: size).foregroundColor(.gray)
            @unknown default: EmptyView()
            }
        }
    }
}

extension View {
    func mixedGridStyle() -> some View {
        self
            .padding(6)
            .background(Color(uiColor: .secondarySystemBackground))
            .cornerRadius(8)
    }
}
