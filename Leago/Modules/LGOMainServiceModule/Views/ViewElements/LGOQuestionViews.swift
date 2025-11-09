//
//  LGOQuestionViews.swift
//  Leago
//
//  Created by Shuai Zhang on 4/21/24.
//

import SwiftUI
// TODO: clean up code and add loading/saving actions for each type
// Seperate these views into independent files 
struct LGOShortAnswerQuestionView: View {
    var question: LGOShortAnswerQuestion
    @State private var input: String = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(question.title)
                .foregroundColor(.primary)
                .font(Font.system(size: 15))
            
            TextField("Enter your answer", text: $input)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .cornerRadius(5)
        }
        .padding()
        .onAppear {
            if let existingInput = question.input {
                input = existingInput
            }
        }
    }
}

struct LGOMultiSelectionQuestionView: View {
    var question: LGOMultiSelectionQuestion
    
    @State private var selectedIndexes: Set<Int>

    init(question: LGOMultiSelectionQuestion) {
        self.question = question
        _selectedIndexes = State(initialValue: Set(question.selectedIndexes))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(question.title)
                .font(Font.system(size: 15))
                .foregroundColor(.primary)
            
            let selections = question.selections
            ForEach(selections.indices, id: \.self) { index in
                Button(action: {
                    // Toggle selection
                    toggleSelection(for: index)
                }) {
                    HStack {
                        Image(systemName: selectedIndexes.contains(index) ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(selectedIndexes.contains(index) ? .blue : .gray)
                        LGOSelectionButton(
                            isReversedColor: !selectedIndexes.contains(index),
                            title: question.selections[index]
                        )
                        Spacer() // Ensures content is aligned to the left
                    }
                }
              
            }
        }.padding()
    }
    
    private func toggleSelection(for index: Int) {
        if selectedIndexes.contains(index) {
            selectedIndexes.remove(index)
        } else {
            selectedIndexes.insert(index)
        }
    }
}

struct LGOSingleSelectionQuestionView: View {
    var question: LGOSingleSelectionQuestion
    
    @State private var selectedIndex: Int?

    @ViewBuilder
    private var selectionsView: some View {
        if question.selections.count == 2 {
            HStack {
                selectionsContent
            }
        } else {
            VStack {
                selectionsContent
            }
        }
    }

    // Helper to build content, reused in both HStack and VStack
    private var selectionsContent: some View {
        ForEach(question.selections.indices, id: \.self) { index in
            Button(action: { self.selectedIndex = index }) {
                LGOSelectionButton(
                    isReversedColor: selectedIndex != index,
                    title: question.selections[index]
                )
            }
            .frame(maxWidth: question.selections.count == 2 ? .infinity : nil)  // Conditionally set frame
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(question.title)
                .font(Font.system(size: 15))
            selectionsView
        }
        .padding()
    }
}

// refactor the numbers
struct LGOSelectionButton: View {
    var primaryColor = Color.primaryBlue
    var isReversedColor = false
    var title: String

    var body: some View {
        ZStack(alignment: .leading) {
            if !isReversedColor {
                // Normal button style with filled background
                RoundedRectangle(cornerRadius: 8)
                    .foregroundColor(primaryColor)
                
                // Text aligned to the leading edge
                Text(title)
                    .font(Font.system(size: 15))
                    .foregroundColor(.white)
                    .padding(.leading, 16)  // Add padding to align text to the left
            } else {
                // Reversed color style with border
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.black.opacity(0.02)) // Gray background
                RoundedRectangle(cornerRadius: 8)
                    .stroke(primaryColor.opacity(0.5), lineWidth: 0.5) // Primary color stroke
                // Text aligned to the leading edge
                Text(title)
                    .font(Font.system(size: 15))
                    .foregroundColor(.black)
                    .padding(.leading, 16)  // Add padding to align text to the left
            }
        }
        .frame(maxWidth: .infinity, minHeight: 36)  // Ensure it tries to expand to fill the available space
    }
}
