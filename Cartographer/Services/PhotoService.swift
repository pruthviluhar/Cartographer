//
//  PhotoService.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//


import Foundation
import UIKit

// MARK: - Photo Service

final class PhotoService {

    static let shared = PhotoService()

    private let folderName = "PlacePhotos"

    private init() {}

    // MARK: - Photo Directory

    private var photoDirectory: URL {
        let baseDirectory = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        )[0]

        return baseDirectory.appendingPathComponent(
            folderName,
            isDirectory: true
        )
    }

    private func createDirectoryIfNeeded() throws {
        try FileManager.default.createDirectory(
            at: photoDirectory,
            withIntermediateDirectories: true
        )
    }

    // MARK: - Save Photo

    @discardableResult
    func savePhoto(
        _ image: UIImage,
        for placeID: UUID
    ) throws -> String {

        try createDirectoryIfNeeded()

        guard let imageData = image.jpegData(
            compressionQuality: 0.85
        ) else {
            throw PhotoError.conversionFailed
        }

        let fileName = "\(placeID.uuidString).jpg"

        let fileURL = photoDirectory.appendingPathComponent(
            fileName
        )

        try imageData.write(
            to: fileURL,
            options: .atomic
        )

        return fileName
    }

    // MARK: - Load Photo

    func loadPhoto(named fileName: String) -> UIImage? {

        let fileURL = photoDirectory.appendingPathComponent(
            fileName
        )

        guard FileManager.default.fileExists(
            atPath: fileURL.path
        ) else {
            return nil
        }

        guard let imageData = try? Data(contentsOf: fileURL) else {
            return nil
        }

        return UIImage(data: imageData)
    }

    // MARK: - Delete Photo

    func deletePhoto(named fileName: String) throws {

        let fileURL = photoDirectory.appendingPathComponent(
            fileName
        )

        guard FileManager.default.fileExists(
            atPath: fileURL.path
        ) else {
            return
        }

        try FileManager.default.removeItem(at: fileURL)
    }

    // MARK: - Delete All Photos For a Place

    func deletePhoto(for placeID: UUID) throws {

        let fileName = "\(placeID.uuidString).jpg"

        try deletePhoto(named: fileName)
    }

    // MARK: - Photo Error

    enum PhotoError: LocalizedError {

        case conversionFailed

        var errorDescription: String? {
            switch self {
            case .conversionFailed:
                return "Unable to convert the selected photo."
            }
        }
    }
}
