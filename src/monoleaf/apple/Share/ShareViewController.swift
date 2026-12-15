// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: b328966c-3ca1-49de-a512-66b51421bb7a
// Created: 2026
// COMPONENT: Monoleaf Share extension
// PURPOSE: Show the selected document and permit cancellation before saving.
// RELATES: ShareInput.swift
// FLOW: Share sheet -> confirm one document -> complete request after publication.
import UIKit
import OSLog

final class ShareViewController: UIViewController
{
    private let titleLabel = UILabel()
    private let detailLabel = UILabel()
    private let confirm = UIButton(configuration: .filled())
    private let cancel = UIButton(configuration: .plain())
    private var selection: ShareInput?
    private var loading: Task<Void, Never>?

    override func viewDidLoad()
    {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        preferredContentSize = CGSize(width: 420, height: 310)
        titleLabel.font = .preferredFont(forTextStyle: .headline)
        titleLabel.text = "Preparing Markdown…"
        detailLabel.font = .preferredFont(forTextStyle: .body)
        detailLabel.textColor = .secondaryLabel
        for label in [titleLabel, detailLabel]
        {
            label.numberOfLines = 0
            label.adjustsFontForContentSizeCategory = true
            label.textAlignment = .center
        }
        confirm.setTitle("Add to Monoleaf", for: .normal)
        confirm.addTarget(self, action: #selector(save), for: .touchUpInside)
        confirm.isEnabled = false
        cancel.setTitle("Cancel", for: .normal)
        cancel.addTarget(self, action: #selector(dismissShare), for: .touchUpInside)
        arrangeControls()
        let items = extensionContext?.inputItems as? [NSExtensionItem] ?? []
        loading = Task
        {
            await prepare(items)
        }
    }

    private func arrangeControls()
    {
        let scroll = UIScrollView()
        let stack = UIStackView(arrangedSubviews: [titleLabel, detailLabel, confirm, cancel])
        stack.axis = .vertical
        stack.spacing = 16
        scroll.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        scroll.addSubview(stack)
        let safe = view.safeAreaLayoutGuide
        let content = scroll.contentLayoutGuide
        NSLayoutConstraint.activate([
            scroll.leadingAnchor.constraint(equalTo: safe.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: safe.trailingAnchor),
            scroll.topAnchor.constraint(equalTo: safe.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: safe.bottomAnchor),
            stack.topAnchor.constraint(equalTo: content.topAnchor, constant: 28),
            stack.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -20),
            stack.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -24),
            stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -48),
            confirm.heightAnchor.constraint(greaterThanOrEqualToConstant: 44),
            cancel.heightAnchor.constraint(greaterThanOrEqualToConstant: 44)
        ])
    }

    private func prepare(_ items: [NSExtensionItem]) async
    {
        do
        {
            let input = try await ShareInput.load(items)
            guard !Task.isCancelled
            else
            {
                return
            }
            selection = input
            titleLabel.text = input.title
            detailLabel.text = input.detail
            confirm.isEnabled = true
        }
        catch
        {
            titleLabel.text = "Cannot open this item"
            detailLabel.text = "Share one public HTTPS Markdown link, a GitHub Markdown file link, or a UTF-8 " +
                ".md, .markdown or .mdown file up to 16 MiB."
        }
        UIAccessibility.post(notification: .layoutChanged, argument: titleLabel)
    }

    @objc private func save()
    {
        guard let selection
        else
        {
            return
        }
        confirm.isEnabled = false
        cancel.isEnabled = false
        isModalInPresentation = true
        Task
        {
            do
            {
                try await selection.save()
                extensionContext?.completeRequest(returningItems: nil)
            }
            catch
            {
                Logger(subsystem: "us.outcrop.MonoMark.Share", category: "Import").error("Cannot save shared item")
                detailLabel.text = "Monoleaf could not save this item. Open Monoleaf to read pending items, " +
                    "check available storage, then try again."
                confirm.isEnabled = true
                cancel.isEnabled = true
                isModalInPresentation = false
                UIAccessibility.post(notification: .layoutChanged, argument: detailLabel)
            }
        }
    }

    @objc private func dismissShare()
    {
        loading?.cancel()
        extensionContext?.cancelRequest(withError: CocoaError(.userCancelled))
    }
}
