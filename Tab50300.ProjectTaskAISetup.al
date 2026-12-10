table 50300 "Project Task AI Setup"
{
    Caption = 'Project Task AI Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
            DataClassification = SystemMetadata;
        }
        field(2; "Base URL"; Text[250])
        {
            Caption = 'Base URL';
            DataClassification = CustomerContent;
        }
        field(3; Model; Text[100])
        {
            Caption = 'Model';
            DataClassification = CustomerContent;
        }
        field(4; "API Key Set"; Boolean)
        {
            Caption = 'API Key Set';
            Editable = false;
            DataClassification = SystemMetadata;
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
}