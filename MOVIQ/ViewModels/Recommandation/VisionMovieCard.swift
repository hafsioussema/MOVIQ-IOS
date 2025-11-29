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
                            .frame(width: 120, height: 180)
                            .cornerRadius(12)
                            .clipped()
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
                            )
                            .shadow(color: Color.black.opacity(0.3), radius: 8, x: 0, y: 4)

                    case .empty:
                        ProgressView()
                            .frame(width: 120, height: 180)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(12)

                    default:
                        Image(systemName: "film.fill")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(.white.opacity(0.3))
                            .frame(width: 120, height: 180)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(12)
                    }
                }
            } else {
                // Fallback if no poster URL
                Image(systemName: "film.fill")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white.opacity(0.3))
                    .frame(width: 120, height: 180)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
            }

            VStack(alignment: .center, spacing: 4) {
                Text(movie.title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.primaryPurple)
                    .lineLimit(1)
                    .frame(width: 120, height: 14, alignment: .center)

                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.yellow)

                    Text(String(format: "%.1f", movie.rating))
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.yellow.opacity(0.9))
                }
            }
            .frame(width: 120)
        }
        .frame(height: 220)
    }
}

