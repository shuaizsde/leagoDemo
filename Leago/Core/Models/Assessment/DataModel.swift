//
//  DataModel.swift
//  Leago
//
//  Created by Shuai Zhang on 4/21/24.
//

import Foundation

struct LGOSingleSelectionQuestion {
    var title: String
    var selections: [String]
    var selectedIndex: Int?
}

struct LGOMultiSelectionQuestion {
    var title: String
    var selections: [String]
    var selectedIndexes: [Int]
}

struct LGOShortAnswerQuestion {
    var title: String
    var input: String?
}
