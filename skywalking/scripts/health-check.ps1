Invoke-WebRequest http://127.0.0.1:28090/healthcheck -UseBasicParsing | Select-Object StatusCode
Invoke-WebRequest http://127.0.0.1:28091 -UseBasicParsing | Select-Object StatusCode
