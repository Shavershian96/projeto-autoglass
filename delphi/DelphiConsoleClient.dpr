program DelphiConsoleClient;

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Net.HttpClient, System.Net.HttpClientComponent, System.Classes;

var
  Client: TNetHTTPClient;
  Resp: IHTTPResponse;
begin
  try
    Client := TNetHTTPClient.Create(nil);
    try
      Writeln('Chamando GET http://localhost:8080/api/os ...');
      Resp := Client.Get('http://localhost:8080/api/os');
      Writeln('Status: ' + Resp.StatusCode.ToString);
      Writeln('Body:');
      Writeln(Resp.ContentAsString());
    finally
      Client.Free;
    end;
  except
    on E: Exception do
      Writeln('Erro: ' + E.ClassName + ' - ' + E.Message);
  end;
  Writeln('Pressione ENTER para sair...');
  Readln;
end.
