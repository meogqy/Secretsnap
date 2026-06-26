import Foundation

/// Typed gallery photo viewer route — avoids `String` collisions on the navigation stack.
struct GalleryPhotoRoute: Hashable {
    let uuid: String
}

/// Typed album-scoped photo viewer route.
struct AlbumPhotoRoute: Hashable {
    let uuid: String
}
