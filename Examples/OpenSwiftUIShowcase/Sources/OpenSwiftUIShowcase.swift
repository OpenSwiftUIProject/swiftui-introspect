import OpenSwiftUI
import OSLog
import SwiftUIIntrospect
import UIKit

@main
struct OpenSwiftUIShowcase: OpenSwiftUI.App {
	var body: some Scene {
		WindowGroup {
			IntrospectionControls()
		}
	}
}

private struct IntrospectionControls: View {
	@State private var sliderValue = 0.5
	@State private var switchValue = true

	private let log = Logger(
		subsystem: "org.openswiftuiproject.openswiftui.introspect-showcase",
		category: "Introspection",
	)

	var body: some View {
		VStack(spacing: 24) {
			Text("OpenSwiftUI Introspection")
				.font(.headline)

			Slider(value: $sliderValue, in: 0...1)
				.introspect(.slider, on: .iOS(.v18, .v26, .v27)) { slider in
					slider.minimumTrackTintColor = .systemPink
					slider.thumbTintColor = .systemOrange
					log.notice("Matched UISlider")
				}

			Toggle("Switch", isOn: $switchValue)
				.toggleStyle(.switch)
				.introspect(.toggle, on: .iOS(.v18, .v26, .v27)) { toggle in
					toggle.onTintColor = .systemPurple
					log.notice("Matched UISwitch")
				}

			NativeList()
				.frame(height: 140)
				.introspect(.list, on: .iOS(.v18, .v26, .v27)) { collectionView in
					collectionView.backgroundColor = .systemCyan
					collectionView.backgroundView?.backgroundColor = .systemCyan
					log.notice("Matched UICollectionView")
				}
		}
		.padding(32)
	}
}

private struct NativeList: UIViewRepresentable {
	func makeCoordinator() -> Coordinator {
		Coordinator()
	}

	func makeUIView(context: Context) -> UICollectionView {
		var configuration = UICollectionLayoutListConfiguration(appearance: .insetGrouped)
		configuration.backgroundColor = .clear
		let layout = UICollectionViewCompositionalLayout.list(using: configuration)
		let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
		collectionView.backgroundView = UIView()
		collectionView.dataSource = context.coordinator
		return collectionView
	}

	func updateUIView(_ collectionView: UICollectionView, context: Context) {}

	final class Coordinator: NSObject, UICollectionViewDataSource {
		private let cells = UICollectionView.CellRegistration<UICollectionViewListCell, String> { cell, _, title in
			var content = cell.defaultContentConfiguration()
			content.text = title
			cell.contentConfiguration = content
		}

		func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
			2
		}

		func collectionView(
			_ collectionView: UICollectionView,
			cellForItemAt indexPath: IndexPath,
		) -> UICollectionViewCell {
			collectionView.dequeueConfiguredReusableCell(
				using: cells,
				for: indexPath,
				item: "Item " + String(indexPath.item + 1),
			)
		}
	}
}

#Preview {
		IntrospectionControls()
}
