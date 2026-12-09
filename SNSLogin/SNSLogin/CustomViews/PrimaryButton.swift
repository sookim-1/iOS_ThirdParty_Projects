//
//  PrimaryButton.swift
//  SNSLogin
//
//  Created by sookim on 12/11/23.
//

import UIKit

final class PrimaryButton: UIButton {
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    convenience init(
        title: String,
        color: UIColor,
        foregroundColor: UIColor = .white,
        accessibilityIdentifier: String? = nil
    ) {
        self.init(frame: .zero)
        configure(title: title, color: color, foregroundColor: foregroundColor)
        self.accessibilityIdentifier = accessibilityIdentifier
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        translatesAutoresizingMaskIntoConstraints = false
        heightAnchor.constraint(greaterThanOrEqualToConstant: 48).isActive = true
    }

    private func configure(title: String, color: UIColor, foregroundColor: UIColor) {
        var configuration = UIButton.Configuration.filled()
        configuration.title = title
        configuration.baseBackgroundColor = color
        configuration.baseForegroundColor = foregroundColor
        configuration.cornerStyle = .medium
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16)
        self.configuration = configuration
        titleLabel?.font = .preferredFont(forTextStyle: .headline)
    }
}
