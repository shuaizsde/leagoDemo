//
//  QuestionViews.swift
//  Leago
//
//  Created by Shuai Zhang on 4/21/24.
//

import SwiftUI

struct LGOQuestionSectionView: View {
    // TODO: ViewModel to control section number, managing all the questions and saving the answers
    // 1 single viewModel as environment object should control all the sections and questions
    // var viewModel: AssessmentViewModel
    
    // TODO: clicking on next will go to the next section, add nav back button to go back.
    var body: some View {
        ScrollView {
            VStack {
                // TODO: section indicator, see figma
                // ProcessIndicator(section: viewModel.section)
                LGOSingleSelectionQuestionView(
                    question: LGOSingleSelectionQuestion(
                        title: "1. What is your highest level of education?",
                        selections: ["Bachelor's degree", "Master's degree", "Doctoral degree", "None of the above"],
                        selectedIndex: nil
                    )
                )

                LGOShortAnswerQuestionView(
                    question: LGOShortAnswerQuestion(title: "2. Whats up?")
                )

                LGOMultiSelectionQuestionView(
                    question: LGOMultiSelectionQuestion(
                        title: "3. How many publications do you have?",
                        selections: ["aaa", "bbb", "ccc"],
                        selectedIndexes: []
                    )
                )
                
                Spacer()
                LGOButton(title: "Next")
                    .padding()
            }
        }
    }
}


#Preview {
    LGOQuestionSectionView()
}
