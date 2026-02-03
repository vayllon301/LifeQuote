//
//  Supabase.swift
//  LifeQuote
//
//  Created by Blanca Barrufet on 15/12/25.
//

import Foundation
import Supabase

final class SupabaseManager {
    static let shared = SupabaseManager()
    
    let client: SupabaseClient
    
    private init() {
        client = SupabaseClient(
            supabaseURL: URL(string: "https://ycdnycmuajnqmiqdccbh.supabase.co")!,
            supabaseKey: "sb_publishable_PTW_ttqMSL1Vh_VIbMMzsQ_pmk9_ftl"
        )
    }
}
