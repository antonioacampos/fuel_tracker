# Fuel Tracker

Aplicativo Flutter para rastreamento de consumo de gasolina.

## Requisitos

- Flutter SDK 3.0 ou superior
- Dart SDK (incluído no Flutter)

## Instalação

1. Clone ou baixe o projeto

2. Navegue até o diretório:
```
cd fuel_tracker
```

3. Instale as dependências:
```
flutter pub get
```

## Executando o Aplicativo

O aplicativo foi testado e funciona corretamente no Chrome. Para rodar no Windows desktop pode haver problemas com sqflite.

Para executar no navegador Chrome:
```
flutter run -d chrome
```

Se o comando acima não funcionar, liste os dispositivos disponíveis:
```
flutter devices
```

Depois use:
```
flutter run -d <device_name>
```

## Funcionalidades

- Adicionar registros de abastecimento
- Visualizar lista de registros
- Editar registros existentes
- Deletar registros
- Cálculos automáticos:
  - KM percorrido (KM Final - KM Inicial)
  - Custo total (Litros x Preço)
  - Consumo (KM Percorrido / Litros)

## Campos do Registro

Cada registro contém:
- Data e hora
- KM Inicial
- KM Final
- Litros abastecidos
- Preço por litro

## Entrada de Números

Os campos numéricos aceitam tanto ponto (.) quanto vírgula (,) como separador decimal.

Exemplos válidos:
- 1000.5
- 1000,5
- 5.89
- 5,89

## Dados

Os dados são salvos em arquivo JSON no disco. No Windows e Linux, os dados são salvos em:
```
%TEMP%\fuel_tracker_data.json
```

Os dados persistem entre execuções do aplicativo.

## Estrutura do Projeto

```
lib/
├── main.dart                      Ponto de entrada
├── models/
│   └── fuel_record.dart          Modelo de dados
├── database/
│   └── database_service.dart     Gerenciador de dados
└── screens/
    ├── home_screen.dart          Tela principal
    └── form_screen.dart          Formulário
```

## Dependências

- sqflite: Banco de dados
- path: Manipulação de caminhos
- intl: Formatação de datas

## Compilação para Release

Android:
```
flutter build apk --release
```

iOS:
```
flutter build ios --release
```

Web:
```
flutter build web --release
```

## Solução de Problemas

Se o aplicativo não inicia:

1. Limpe o build:
```
flutter clean
```

2. Instale as dependências novamente:
```
flutter pub get
```

3. Execute novamente:
```
flutter run -d chrome
```

Se continuar com problemas, verifique a instalação do Flutter:
```
flutter doctor
```

## Notas

- O aplicativo funciona melhor no Chrome durante desenvolvimento
- Windows desktop pode ter limitações com sqflite, use web como alternativa
- Dados são salvos automaticamente
