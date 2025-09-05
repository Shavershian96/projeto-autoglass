# Build stage
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY Autoglass.Orders.Api.csproj ./
RUN dotnet restore Autoglass.Orders.Api.csproj
COPY . .
RUN dotnet publish Autoglass.Orders.Api.csproj -c Release -o /app/publish

# Runtime stage
FROM mcr.microsoft.com/dotnet/aspnet:8.0
WORKDIR /app
ENV ASPNETCORE_URLS=http://+:8080
COPY --from=build /app/publish .
EXPOSE 8080
ENTRYPOINT ["dotnet", "Autoglass.Orders.Api.dll"]
