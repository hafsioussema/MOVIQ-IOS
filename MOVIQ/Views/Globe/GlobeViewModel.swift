import Foundation
import Combine

class GlobeViewModel: ObservableObject {
    @Published var selectedCountry: String? = nil
    @Published var isRotating = false
    
    func selectCountry(_ country: String) {
        selectedCountry = country
    }
    
    func clearSelection() {
        selectedCountry = nil
    }
}

