import SwiftUI
import MapKit
@preconcurrency import SwiftData

// MARK: - Navigation routes

enum FootprintNav: Hashable {
    case map
    case locationGrid(FootprintRegion)
    case photoViewer(uuid: String)
}

// MARK: - Footprint map

struct AssetFootprintMapView: View {
    var onOpenGrid: (FootprintRegion) -> Void

    @Environment(\.modelContext) private var modelContext
    @State private var geoPhotos: [PhotoItemSnapshot] = []
    @State private var queryRefreshID = 0

    @State private var position: MapCameraPosition = .region(FootprintMapCameraDefaults.chinaWideRegion)
    @State private var clusters: [FootprintCluster] = []
    @State private var records: [FootprintLocationRecord] = []
    @State private var latitudeSpan: Double = FootprintMapCameraDefaults.chinaWideRegion.span.latitudeDelta
    @State private var isLoading = true
    @State private var selectedClusterID: String?
    @State private var photoByUUID: [String: PhotoItemSnapshot] = [:]

    private var isEmptyState: Bool { !isLoading && records.isEmpty }

    private var geoPhotoReloadToken: String {
        "\(queryRefreshID)-\(geoPhotos.count)-\(geoPhotos.first?.uuid ?? "")"
    }

    var body: some View {
        ZStack {
            mapContent

            if isLoading {
                loadingOverlay
            }

            if isEmptyState {
                emptyStateScrim
                emptyStateHUD
            }
        }
        .navigationTitle(L10n.footprintTitle)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: queryRefreshID) {
            await reloadGeoPhotos()
        }
        .task(id: geoPhotoReloadToken) {
            let hadRecords = !records.isEmpty
            await loadFootprints(animateFlyIn: !hadRecords && !geoPhotos.isEmpty)
        }
        .onReceive(NotificationCenter.default.publisher(for: VaultStoreNotifications.dataDidChange)) { _ in
            queryRefreshID &+= 1
        }
    }

    private var mapContent: some View {
        Map(position: $position) {
            ForEach(clusters) { cluster in
                Annotation("", coordinate: cluster.coordinate, anchor: .bottom) {
                    FootprintClusterMarker(
                        photo: photoByUUID[cluster.latestPhotoUUID],
                        count: cluster.count,
                        isSelected: selectedClusterID == cluster.id
                    )
                    .onTapGesture {
                        handleClusterTap(cluster)
                    }
                }
            }
        }
        .mapStyle(.standard(elevation: .realistic))
        .onMapCameraChange(frequency: .onEnd) { context in
            latitudeSpan = context.region.span.latitudeDelta
            recluster()
        }
    }

    private var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.12)
                .ignoresSafeArea()
            ProgressView(L10n.footprintLoading)
                .padding(20)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .allowsHitTesting(true)
    }

    private var emptyStateScrim: some View {
        Color.black.opacity(0.28)
            .ignoresSafeArea()
            .allowsHitTesting(false)
    }

    private var emptyStateHUD: some View {
        VStack(spacing: 10) {
            Image(systemName: "map")
                .font(.system(size: 34, weight: .medium))
                .foregroundStyle(VaultPalette.primary)
                .symbolRenderingMode(.hierarchical)

            Text(L10n.footprintEmptyTitle)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.primary)

            Text(L10n.footprintEmptyMessage)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 22)
        .frame(maxWidth: 320)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.18), radius: 18, y: 8)
        .padding(.horizontal, 24)
        .allowsHitTesting(false)
    }

    private func reloadGeoPhotos() async {
        let snapshots = (try? VaultQueryRepository.shared.geoTaggedPhotoSnapshots(in: modelContext)) ?? []
        geoPhotos = snapshots
        photoByUUID = Dictionary(uniqueKeysWithValues: snapshots.map { ($0.uuid, $0) })
    }

    private func loadFootprints(animateFlyIn: Bool) async {
        await MainActor.run { isLoading = true }

        let snapshot = geoPhotos
        let extracted = await Task.detached(priority: .userInitiated) {
            FootprintClusterEngine.records(from: snapshot)
        }.value

        let fitting = regionForRecords(extracted, flyInClose: animateFlyIn)
        let defaultRegion = FootprintMapCameraDefaults.initialRegion()
        let initialSpan = fitting?.span.latitudeDelta ?? defaultRegion.span.latitudeDelta
        let initialClusters = FootprintClusterEngine.cluster(
            records: extracted,
            latitudeSpan: initialSpan
        )

        await MainActor.run {
            records = extracted
            latitudeSpan = initialSpan
            clusters = initialClusters

            if let fitting {
                applyCamera(
                    to: fitting,
                    animated: animateFlyIn
                )
            } else {
                applyCamera(to: defaultRegion, animated: false)
            }

            isLoading = false
        }
    }

    private func regionForRecords(
        _ records: [FootprintLocationRecord],
        flyInClose: Bool
    ) -> MKCoordinateRegion? {
        guard !records.isEmpty else { return nil }
        if flyInClose,
           records.count == 1,
           let first = records.first {
            return FootprintMapCameraDefaults.region(
                centering: CLLocationCoordinate2D(latitude: first.latitude, longitude: first.longitude)
            )
        }
        return FootprintClusterEngine.regionFitting(records: records)
    }

    private func applyCamera(to region: MKCoordinateRegion, animated: Bool) {
        if animated {
            // Spring is the right curve for map pans — `easeInOut(0.8)` felt
            // like the camera was plowing through molasses when clustering.
            withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                position = .region(region)
            }
        } else {
            position = .region(region)
        }
        latitudeSpan = region.span.latitudeDelta
    }

    private func recluster() {
        guard !records.isEmpty else {
            clusters = []
            return
        }
        clusters = FootprintClusterEngine.cluster(
            records: records,
            latitudeSpan: latitudeSpan
        )
    }

    private func handleClusterTap(_ cluster: FootprintCluster) {
        if FootprintClusterEngine.isFullyZoomed(latitudeSpan: latitudeSpan, cluster: cluster) {
            // Penetrating into a fully-zoomed cluster is a navigation moment
            // (the user is about to leave the map), so it deserves a medium tap.
            HapticFeedback.mediumImpact()
            onOpenGrid(cluster.region)
            return
        }

        // Zoom-in tap: light impact matches the system Maps app's behavior.
        HapticFeedback.lightImpact()
        selectedClusterID = cluster.id
        let target = MKCoordinateRegion(
            center: cluster.coordinate,
            span: cluster.region.coordinateSpan
        )
        applyCamera(to: target, animated: true)
        recluster()
    }
}

// MARK: - Cluster marker

private struct FootprintClusterMarker: View {
    let photo: PhotoItemSnapshot?
    let count: Int
    let isSelected: Bool

    @State private var thumbnail: UIImage?

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color(.secondarySystemBackground))
                    .frame(width: 52, height: 52)
                    .shadow(color: .black.opacity(0.25), radius: 4, y: 2)

                if let thumbnail {
                    Image(uiImage: thumbnail)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 48, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                } else {
                    Image(systemName: "photo")
                        .foregroundStyle(.secondary)
                }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(isSelected ? VaultPalette.primary : Color.white, lineWidth: isSelected ? 3 : 2)
            }

            if count > 1 {
                Text(L10n.footprintClusterCount(count))
                    .font(.caption2.weight(.bold).monospacedDigit())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(VaultPalette.primaryDeep)
                    .clipShape(Capsule())
                    .offset(x: 8, y: -8)
            }
        }
        .task(id: photo?.uuid) {
            await loadThumbnail()
        }
    }

    private func loadThumbnail() async {
        guard let photo,
              let vmk = SessionRepository.shared.session?.vmk else { return }
        if let image = await GalleryThumbnailLoader.shared.image(for: photo, vmk: vmk) {
            thumbnail = image
        }
    }
}

// MARK: - Filtered grid for a footprint region

struct FootprintLocationGridView: View {
    let region: FootprintRegion
    var onSelectPhoto: (String) -> Void

    @Environment(\.modelContext) private var modelContext
    @State private var geoPhotos: [PhotoItemSnapshot] = []
    @State private var queryRefreshID = 0
    @State private var filteredPhotos: [PhotoItemSnapshot] = []

    var body: some View {
        Group {
            if filteredPhotos.isEmpty {
                ContentUnavailableView(
                    L10n.footprintEmptyTitle,
                    systemImage: "photo.on.rectangle.angled",
                    description: Text(L10n.footprintGridEmpty)
                )
            } else {
                ScrollView {
                    LazyVGrid(columns: galleryThreeColumns, spacing: 2) {
                        ForEach(filteredPhotos) { photo in
                            GalleryGridItemView(snapshot: photo)
                                .onTapGesture {
                                    onSelectPhoto(photo.uuid)
                                }
                        }
                    }
                    .padding(2)
                }
            }
        }
        .navigationTitle(L10n.footprintLocationTitle)
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Text(L10n.galleryPhotoCount(filteredPhotos.count))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .background(.bar)
        }
        .task(id: queryRefreshID) {
            let snapshots = (try? VaultQueryRepository.shared.geoTaggedPhotoSnapshots(in: modelContext)) ?? []
            geoPhotos = snapshots
            filteredPhotos = await Task.detached(priority: .userInitiated) {
                VaultPhotoListProjection.footprintFiltered(snapshots: snapshots, region: region)
            }.value
        }
        .onReceive(NotificationCenter.default.publisher(for: VaultStoreNotifications.dataDidChange)) { _ in
            queryRefreshID &+= 1
        }
    }
}
