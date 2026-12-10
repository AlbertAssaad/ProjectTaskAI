tableextension 50303 "Project Task AI Ext" extends "Project Task"
{
    fields
    {
        field(50310; "AI Suggested Priority"; Text[20])
        {
            Caption = 'AI Suggested Priority';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50311; "AI Summary"; Text[250])
        {
            Caption = 'AI Summary';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50312; "AI Suggested At"; DateTime)
        {
            Caption = 'AI Suggested At';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50313; "AI Model Used"; Text[100])
        {
            Caption = 'AI Model Used';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }
}