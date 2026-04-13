// WidgetModels.swift
//
// This file re-declares the minimal model types needed by the widget extension
// without depending on the main app target directly.
// Keep in sync with HeresMyCard/Models/*.swift

import Foundation
import SwiftUI

// NOTE: In Xcode, add the following source files to BOTH targets
// (HeresMyCard and HeresMyCardWidget) instead of using this file:
//   - Models/BusinessCard.swift
//   - Models/CardTemplate.swift
//   - Models/CustomField.swift
//   - Views/Templates/CardRenderView.swift
//   - Views/Templates/[All six template views]
//   - Views/Shared/AppTheme.swift
//
// OR create a Swift Package for shared code.
//
// This file exists as documentation / placeholder.
// Xcode's "Target Membership" checkbox handles the actual sharing.
