import UIKit

// MARK: - Shared highlight animation

enum PhotoGridCellHighlightAnimation {
    private static let browseScale: CGFloat = 0.95
    private static let browseAlpha: CGFloat = 0.9
    private static let selectedScale: CGFloat = 1.02
    private static let pressedScale: CGFloat = 0.96
    private static let pressedAlpha: CGFloat = 0.88

    static func applyBrowseHighlight(to view: UIView, highlighted: Bool, animated: Bool) {
        applyTransform(
            to: view,
            scale: highlighted ? browseScale : 1,
            alpha: highlighted ? browseAlpha : 1,
            animated: animated
        )
    }

    static func applySelectionFeedback(
        to view: UIView,
        isSelected: Bool,
        isPressed: Bool,
        animated: Bool
    ) {
        // Photos selection mode: veil + checkmark only — no scale pulse that reads as a flash.
        applyTransform(to: view, scale: 1, alpha: 1, animated: animated)
    }

    private static func applyTransform(
        to view: UIView,
        scale: CGFloat,
        alpha: CGFloat,
        animated: Bool
    ) {
        let transform = scale == 1
            ? CGAffineTransform.identity
            : CGAffineTransform(scaleX: scale, y: scale)

        let updates = {
            view.transform = transform
            view.alpha = alpha
        }

        guard animated else {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            updates()
            CATransaction.commit()
            return
        }

        UIView.animate(
            withDuration: 0.15,
            delay: 0,
            usingSpringWithDamping: 0.7,
            initialSpringVelocity: 0,
            options: [.allowUserInteraction, .beginFromCurrentState, .curveEaseOut],
            animations: updates
        )
    }
}

// MARK: - UIKit thumbnail cell

/// Native Photos-style grid tile — no `UIHostingController`.
/// Used for vault photo browse and drag-select grids.
final class PhotoGridUIKitThumbnailCell: UICollectionViewCell {
    static let reuseIdentifier = "PhotoGridUIKitThumbnailCell"

    static let brandUIColor = VaultPalette.primaryUIColor
    private static let cornerRadius: CGFloat = 2
    private static let selectedCheckmarkImage: UIImage? = {
        var config = UIImage.SymbolConfiguration(pointSize: 22, weight: .bold)
        config = config.applying(UIImage.SymbolConfiguration(paletteColors: [.white, brandUIColor]))
        return UIImage(systemName: "checkmark.circle.fill", withConfiguration: config)
    }()
    private static let unselectedCircleImage: UIImage? = {
        let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .regular)
        return UIImage(systemName: "circle", withConfiguration: config)
    }()

    private let thumbnailImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = .secondarySystemBackground
        return imageView
    }()

    private let placeholderIconView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .secondaryLabel
        imageView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 28, weight: .regular)
        return imageView
    }()

    private let mediaBadgeLabel: UILabel = {
        let label = UILabel()
        label.font = .monospacedDigitSystemFont(ofSize: 11, weight: .semibold)
        label.textColor = .white
        label.textAlignment = .center
        label.backgroundColor = UIColor.black.withAlphaComponent(0.55)
        label.layer.cornerRadius = 8
        label.layer.masksToBounds = true
        label.isHidden = true
        return label
    }()

    private let selectionVeil: UIView = {
        let view = UIView()
        view.isHidden = true
        view.isUserInteractionEnabled = false
        return view
    }()

    private let checkmarkView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 22, weight: .bold)
        imageView.layer.shadowColor = UIColor.black.cgColor
        imageView.layer.shadowOpacity = 0.45
        imageView.layer.shadowRadius = 2
        imageView.layer.shadowOffset = CGSize(width: 0, height: 1)
        imageView.isHidden = true
        return imageView
    }()

    private let pinBadgeView: UIImageView = {
        let imageView = UIImageView(image: UIImage(systemName: "pin.fill"))
        imageView.tintColor = .white
        imageView.contentMode = .scaleAspectFit
        imageView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 10, weight: .semibold)
        imageView.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        imageView.layer.cornerRadius = 10
        imageView.layer.masksToBounds = true
        imageView.isHidden = true
        return imageView
    }()

    private(set) var itemID: String?
    private var browseHighlightEnabled = false
    private var selectionModeEnabled = false
    private var isBrowseHighlighted = false
    private var photoIsSelected = false
    private var photoIsPressed = false

    private var loadTask: Task<Void, Never>?

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        contentView.isUserInteractionEnabled = false
        contentView.layer.cornerRadius = Self.cornerRadius
        contentView.layer.cornerCurve = .continuous
        contentView.clipsToBounds = true
        layoutContent()
        registerForTraitChanges([UITraitUserInterfaceStyle.self]) { (self: PhotoGridUIKitThumbnailCell, previousTraitCollection: UITraitCollection) in
            if self.traitCollection.hasDifferentColorAppearance(comparedTo: previousTraitCollection) {
                self.updateSelectionVeilColor()
            }
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        loadTask?.cancel()
        loadTask = nil
        itemID = nil
        browseHighlightEnabled = false
        selectionModeEnabled = false
        isBrowseHighlighted = false
        photoIsSelected = false
        photoIsPressed = false
        thumbnailImageView.image = nil
        placeholderIconView.isHidden = false
        mediaBadgeLabel.isHidden = true
        selectionVeil.isHidden = true
        checkmarkView.isHidden = true
        pinBadgeView.isHidden = true
        contentView.transform = .identity
        contentView.alpha = 1
        accessibilityLabel = nil
    }

    func configure(
        snapshot: PhotoItemSnapshot,
        isPinned: Bool,
        selectionMode: Bool,
        isSelected: Bool = false,
        isPressed: Bool = false,
        enableBrowseHighlight: Bool
    ) {
        let id = snapshot.uuid
        let photoChanged = itemID != id

        if photoChanged {
            loadTask?.cancel()
            thumbnailImageView.image = nil
            placeholderIconView.image = UIImage(systemName: placeholderSymbol(for: snapshot.type))
            placeholderIconView.isHidden = false
        }

        itemID = id
        browseHighlightEnabled = enableBrowseHighlight
        selectionModeEnabled = selectionMode
        let interactive = enableBrowseHighlight && !selectionMode
        isUserInteractionEnabled = interactive
        contentView.isUserInteractionEnabled = interactive
        accessibilityLabel = snapshot.fileName

        configureMediaBadge(for: snapshot)
        pinBadgeView.isHidden = !isPinned
        checkmarkView.isHidden = !selectionMode

        applySelectionVisuals(isSelected: isSelected, isPressed: isPressed, animated: false)
        updateSelectionVeilColor()

        if photoChanged {
            loadThumbnail(for: snapshot)
        }

        refreshVisualState(animated: false)
    }

    /// Imperative selection update — called from `PhotoGridSelectionCellRenderer`
    /// during drag-select; bypasses SwiftUI observation entirely.
    func applySelectionVisuals(isSelected: Bool, isPressed: Bool, animated: Bool) {
        photoIsSelected = isSelected
        photoIsPressed = isPressed
        applySelectionChrome()
        refreshVisualState(animated: animated)
    }

    func setBrowseHighlighted(_ highlighted: Bool, animated: Bool = true) {
        guard browseHighlightEnabled else { return }
        isBrowseHighlighted = highlighted
        refreshVisualState(animated: animated)
    }

    // MARK: - Private

    private func layoutContent() {
        thumbnailImageView.translatesAutoresizingMaskIntoConstraints = false
        placeholderIconView.translatesAutoresizingMaskIntoConstraints = false
        selectionVeil.translatesAutoresizingMaskIntoConstraints = false
        checkmarkView.translatesAutoresizingMaskIntoConstraints = false
        pinBadgeView.translatesAutoresizingMaskIntoConstraints = false
        mediaBadgeLabel.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(thumbnailImageView)
        contentView.addSubview(placeholderIconView)
        contentView.addSubview(selectionVeil)
        contentView.addSubview(mediaBadgeLabel)
        contentView.addSubview(pinBadgeView)
        contentView.addSubview(checkmarkView)

        NSLayoutConstraint.activate([
            thumbnailImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            thumbnailImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            thumbnailImageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            thumbnailImageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            placeholderIconView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            placeholderIconView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            placeholderIconView.widthAnchor.constraint(equalTo: contentView.widthAnchor, multiplier: 0.4),
            placeholderIconView.heightAnchor.constraint(equalTo: placeholderIconView.widthAnchor),

            selectionVeil.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            selectionVeil.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            selectionVeil.topAnchor.constraint(equalTo: contentView.topAnchor),
            selectionVeil.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            checkmarkView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            checkmarkView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -6),
            checkmarkView.widthAnchor.constraint(equalToConstant: 24),
            checkmarkView.heightAnchor.constraint(equalToConstant: 24),

            pinBadgeView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            pinBadgeView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 6),
            pinBadgeView.widthAnchor.constraint(equalToConstant: 20),
            pinBadgeView.heightAnchor.constraint(equalToConstant: 20),

            mediaBadgeLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -6),
            mediaBadgeLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            mediaBadgeLabel.heightAnchor.constraint(equalToConstant: 20),
        ])
    }

    /// Veil + checkmark — always instant during marquee (matches Photos drag-select).
    private func applySelectionChrome() {
        selectionVeil.isHidden = !(selectionModeEnabled && photoIsSelected)
        updateCheckmark()
    }

    private func updateCheckmark() {
        guard selectionModeEnabled else {
            checkmarkView.isHidden = true
            return
        }
        checkmarkView.isHidden = false
        if photoIsSelected {
            checkmarkView.image = Self.selectedCheckmarkImage
            checkmarkView.tintColor = nil
        } else {
            checkmarkView.image = Self.unselectedCircleImage
            checkmarkView.tintColor = .white
        }
        checkmarkView.accessibilityIdentifier = photoIsSelected ? "photo.selected" : "photo.unselected"
    }

    private func updateSelectionVeilColor() {
        let isDark = traitCollection.userInterfaceStyle == .dark
        selectionVeil.backgroundColor = isDark
            ? UIColor.white.withAlphaComponent(0.10)
            : UIColor.black.withAlphaComponent(0.15)
    }

    private func refreshVisualState(animated: Bool) {
        if selectionModeEnabled {
            PhotoGridCellHighlightAnimation.applySelectionFeedback(
                to: contentView,
                isSelected: photoIsSelected,
                isPressed: photoIsPressed,
                animated: animated
            )
        } else {
            PhotoGridCellHighlightAnimation.applyBrowseHighlight(
                to: contentView,
                highlighted: isBrowseHighlighted,
                animated: animated
            )
        }
    }

    private func loadThumbnail(for snapshot: PhotoItemSnapshot) {
        loadTask = Task { @MainActor [weak self] in
            guard let self, let vmk = SessionRepository.shared.session?.vmk else { return }
            guard let image = await GalleryThumbnailLoader.shared.image(for: snapshot, vmk: vmk) else { return }
            guard !Task.isCancelled, self.itemID == snapshot.uuid else { return }
            self.thumbnailImageView.image = image
            self.placeholderIconView.isHidden = true
        }
    }

    private func configureMediaBadge(for snapshot: PhotoItemSnapshot) {
        if snapshot.type.isVideo, let duration = snapshot.videoDuration, duration > 0 {
            mediaBadgeLabel.text = "  \(formatDuration(duration))  "
            mediaBadgeLabel.isHidden = false
            return
        }
        if snapshot.type.isVideo {
            mediaBadgeLabel.text = "  \(L10n.videoBadge)  "
            mediaBadgeLabel.isHidden = false
            return
        }
        if snapshot.type.isAudio {
            mediaBadgeLabel.text = "  \(L10n.audioBadge)  "
            mediaBadgeLabel.isHidden = false
            return
        }
        mediaBadgeLabel.isHidden = true
    }

    private func placeholderSymbol(for type: PhotoType) -> String {
        if type.isAudio { return "waveform" }
        if type.isVideo { return "video.fill" }
        return "photo"
    }

    private func formatDuration(_ seconds: Double) -> String {
        guard seconds.isFinite, seconds >= 0 else { return "0:00" }
        let total = Int(seconds.rounded())
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%d:%02d", m, s)
    }
}
