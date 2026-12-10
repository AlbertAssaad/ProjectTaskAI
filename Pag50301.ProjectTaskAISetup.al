page 50301 "Project Task AI Setup"
{
    Caption = 'Project Task AI Setup';
    PageType = Card;
    SourceTable = "Project Task AI Setup";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = Administration;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Service)
            {
                Caption = 'Service';

                field("Base URL"; Rec."Base URL")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the base address of the OpenAI-compatible endpoint.';
                }
                field(Model; Rec.Model)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the model id to call.';
                }
                field("API Key Set"; Rec."API Key Set")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether an API key is stored.';
                }
                field(ApiKeyInput; ApiKeyInput)
                {
                    Caption = 'API Key';
                    ApplicationArea = All;
                    ExtendedDatatype = Masked;
                    ToolTip = 'Paste the key. It is stored encrypted and never shown again.';

                    trigger OnValidate()
                    begin
                        SaveApiKey();
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert();
        end;
    end;

    [NonDebuggable]
    local procedure SaveApiKey()
    var
        ProjectTaskAI: Codeunit "Project Task AI";
        KeyAsSecret: SecretText;
    begin
        if ApiKeyInput = '' then
            exit;

        KeyAsSecret := ApiKeyInput;
        Clear(ApiKeyInput);

        ProjectTaskAI.StoreApiKey(KeyAsSecret);

        Rec."API Key Set" := true;
        Rec.Modify(true);
    end;

    var
        ApiKeyInput: Text;
}