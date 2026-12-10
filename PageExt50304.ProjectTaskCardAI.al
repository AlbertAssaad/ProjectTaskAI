pageextension 50304 "Project Task Card AI" extends "Project Task Card"
{
    layout
    {
        addlast(Content)
        {
            group(AISuggestion)
            {
                Caption = 'AI Suggestion';

                field("AI Suggested Priority"; Rec."AI Suggested Priority")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the priority the model suggested.';
                }
                field("AI Summary"; Rec."AI Summary")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the one-line summary the model wrote.';
                }
                field("AI Suggested At"; Rec."AI Suggested At")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the suggestion was made.';
                }
                field("AI Model Used"; Rec."AI Model Used")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies which model made the suggestion.';
                }
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(SuggestPriority)
            {
                Caption = 'Suggest Priority';
                ApplicationArea = All;
                Image = Sparkle;
                ToolTip = 'Sends the description to the AI model and stores its suggestion.';

                trigger OnAction()
                var
                    ProjectTaskAI: Codeunit "Project Task AI";
                begin
                    ProjectTaskAI.SuggestPriority(Rec);
                    CurrPage.Update(false);
                end;
            }
        }
    }
}