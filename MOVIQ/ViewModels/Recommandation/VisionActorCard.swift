import SwiftUI

struct VisionActorCard: View {
    var name: String
    var confidence: Double
    var imageUrl: String? = nil

    var body: some View {
        HStack(spacing: 16) {
            // IMAGE
            if let imageUrl = imageUrl, let url = URL(string: imageUrl) {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    ProgressView()
                }
                .frame(width: 60, height: 60)
                .clipShape(Circle())
            } else {
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 60, height: 60)
                    .overlay(Text(String(name.prefix(1))).font(.title))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.headline)

                Text("\(Int(confidence))% match")
                    .font(.subheadline)
                    .foregroundColor(.blue)
            }

            Spacer()
        }
        .padding()
        .background(Color.white.opacity(0.15))
        .cornerRadius(15)
    }
}
