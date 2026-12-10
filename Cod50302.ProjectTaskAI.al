codeunit 50302 "Project Task AI"
{
    var
        ApiKeyTok: Label 'ProjectTaskAIApiKey', Locked = true;
        SystemPromptTok: Label 'You classify project tasks. Reply with only a JSON object with exactly two keys: "priority", one of "High", "Medium" or "Low", and "summary", a single sentence under 120 characters. No other text.', Locked = true;
        NoAnswerErr: Label 'The AI service did not respond: %1';
        ServiceRefusedErr: Label 'The AI service returned an error: %1 %2.';
        BlockedErr: Label 'Outbound calls are blocked for this extension. Open Extension Management, click this extension, and turn on Allow HttpClient Requests.';
        NotJsonErr: Label 'The AI service response is not valid JSON.';
        NoContentErr: Label 'The AI service response has no message content.';
        ModelDidNotReturnJsonErr: Label 'The model did not answer with a JSON object.';

    procedure StoreApiKey(KeyAsSecret: SecretText)
    begin
        if EncryptionEnabled() then
            IsolatedStorage.SetEncrypted(ApiKeyTok, KeyAsSecret, DataScope::Company)
        else
            IsolatedStorage.Set(ApiKeyTok, KeyAsSecret, DataScope::Company);
    end;

    // GetApiKey, SuggestPriority and ApplySuggestion go here.
    local procedure GetApiKey() KeyAsSecret: SecretText
    begin
        IsolatedStorage.Get(ApiKeyTok, DataScope::Company, KeyAsSecret);
    end;

    procedure SuggestPriority(var ProjectTask: Record "Project Task")
    var
        Setup: Record "Project Task AI Setup";
        Client: HttpClient;
        Content: HttpContent;
        ContentHeaders: HttpHeaders;
        RequestHeaders: HttpHeaders;
        Request: HttpRequestMessage;
        Response: HttpResponseMessage;
        Body: JsonObject;
        Messages: JsonArray;
        SystemMsg: JsonObject;
        UserMsg: JsonObject;
        Format: JsonObject;
        BodyText: Text;
        ResponseText: Text;
    begin
        ProjectTask.TestField(Description);
        Setup.Get();
        Setup.TestField("Base URL");
        Setup.TestField(Model);

        SystemMsg.Add('role', 'system');
        SystemMsg.Add('content', SystemPromptTok);
        Messages.Add(SystemMsg);

        UserMsg.Add('role', 'user');
        UserMsg.Add('content', ProjectTask.Description);
        Messages.Add(UserMsg);

        Format.Add('type', 'json_object');

        Body.Add('model', Setup.Model);
        Body.Add('messages', Messages);
        Body.Add('response_format', Format);
        Body.Add('temperature', 0);
        Body.WriteTo(BodyText);

        Content.WriteFrom(BodyText);
        Content.GetHeaders(ContentHeaders);
        if ContentHeaders.Contains('Content-Type') then
            ContentHeaders.Remove('Content-Type');
        ContentHeaders.Add('Content-Type', 'application/json');

        Request.Method('POST');
        Request.SetRequestUri(Setup."Base URL" + '/chat/completions');
        Request.Content(Content);
        Request.GetHeaders(RequestHeaders);
        if IsolatedStorage.Contains(ApiKeyTok, DataScope::Company) then
            RequestHeaders.Add('Authorization', SecretStrSubstNo('Bearer %1', GetApiKey()));

        Client.Timeout := 120000;
        if not Client.Send(Request, Response) then
            Error(NoAnswerErr, getLastErrorText());

        if not Response.IsSuccessStatusCode() then begin
            if Response.IsBlockedByEnvironment() then
                Error(BlockedErr);
            Error(ServiceRefusedErr, Response.HttpStatusCode(), Response.ReasonPhrase());
        end;

        Response.Content().ReadAs(ResponseText);
        ApplySuggestion(ProjectTask, ResponseText, Setup.Model);
    end;

    local procedure ApplySuggestion(var ProjectTask: Record "Project Task"; ResponseText: Text; ModelUsed: Text)
    var
        Envelope: JsonObject;
        Inner: JsonObject;
        ContentToken: JsonToken;
        PriorityToken: JsonToken;
        SummaryToken: JsonToken;
    begin
        if not Envelope.ReadFrom(ResponseText) then
            Error(NotJsonErr);

        // First decode: the envelope. content is a string, not an object.
        if not Envelope.SelectToken('$.choices[0].message.content', ContentToken) then
            Error(NoContentErr);

        // Second decode: the model's own JSON, which arrived inside that string.
        if not Inner.ReadFrom(ContentToken.AsValue().AsText()) then
            Error(ModelDidNotReturnJsonErr);

        if Inner.Get('priority', PriorityToken) then
            ProjectTask."AI Suggested Priority" :=
                CopyStr(PriorityToken.AsValue().AsText(), 1, MaxStrLen(ProjectTask."AI Suggested Priority"));

        if Inner.Get('summary', SummaryToken) then
            ProjectTask."AI Summary" :=
                CopyStr(SummaryToken.AsValue().AsText(), 1, MaxStrLen(ProjectTask."AI Summary"));

        ProjectTask."AI Suggested At" := CurrentDateTime();
        ProjectTask."AI Model Used" := CopyStr(ModelUsed, 1, MaxStrLen(ProjectTask."AI Model Used"));
        ProjectTask.Modify(true);
    end;

}