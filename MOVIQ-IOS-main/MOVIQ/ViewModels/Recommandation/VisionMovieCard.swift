import SwiftUI

struct VisionMovieCard: View {
    let movie: Movie

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let posterUrl = movie.posterUrl,
               let url = URL(string: posterUrl) {

                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 90, height: 130)
                            .cornerRadius(8)
                            .clipped()

                    case .empty:
                        ProgressView()
                            .frame(width: 90, height: 130)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(8)

                    default:
                        Image(systemName: "film")
                            .frame(width: 90, height: 130)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(movie.title)
                    .font(.caption2)
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .frame(width: 90)

                HStack(spacing: 2) {
                    Image(systemName: "star.fill")
                        .font(.caption2)
                        .foregroundColor(.yellow)

                    Text(String(format: "%.1f", movie.rating))
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
        }
    }
}

