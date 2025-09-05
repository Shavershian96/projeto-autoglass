# Cliente Delphi

## Console (TNetHTTPClient)
Abra `DelphiConsoleClient.dpr`, compile e rode. Ele executa:
- GET `http://localhost:8080/api/os`

## VCL (Exemplo rápido)
Crie um projeto VCL e no Form coloque um TButton (Button1) e um TMemo (Memo1).
Código do OnClick:

```delphi
uses System.Net.HttpClient, System.Net.HttpClientComponent;

procedure TForm1.Button1Click(Sender: TObject);
var
  Client: TNetHTTPClient;
  Resp: IHTTPResponse;
begin
  Memo1.Lines.Clear;
  Client := TNetHTTPClient.Create(nil);
  try
    Resp := Client.Get('http://localhost:8080/api/os');
    Memo1.Lines.Add('Status: ' + Resp.StatusCode.ToString);
    Memo1.Lines.Add(Resp.ContentAsString());
  finally
    Client.Free;
  end;
end;
```
