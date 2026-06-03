# Bolso Jovem

Aplicativo Flutter de educação financeira para jovens brasileiros. O app usa Firebase Auth e Cloud Firestore para cadastro, login e persistência real dos dados simulados de carteira, metas, tarefas, lições, quizzes e medalhas.

Desenvolvido por [SEU NOME]

## Aviso

Este aplicativo é educativo. Os valores registrados são simulações e não representam uma conta bancária real. Não há Pix, cartão real, pagamento real, CPF, endereço ou integração bancária.

## Tecnologias

- Flutter e Dart
- Material 3
- Riverpod
- GoRouter
- Firebase Core
- Firebase Auth
- Cloud Firestore
- Clean Architecture simplificada
- Princípios SOLID

## Arquitetura

```text
lib/
  app/
  core/
    constants/
    errors/
    firebase/
    providers/
    router/
    theme/
  features/
    auth/
      data/
      domain/
      presentation/
    dashboard/
    goals/
    learning/
    profile/
    pro/
    quiz/
    tasks/
    users/
    wallet/
  shared/
    domain/
    presentation/
```

Cada feature separa contratos de domínio, implementação Firebase e apresentação. As telas consomem providers e não acessam Firebase diretamente.

## Como Rodar

Instale as dependências:

```bash
flutter pub get
```

Android com configuração nativa Firebase:

```bash
flutter run
```

Web usando `--dart-define`:

```bash
flutter run -d chrome \
  --dart-define=FIREBASE_API_KEY=... \
  --dart-define=FIREBASE_APP_ID=... \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=... \
  --dart-define=FIREBASE_PROJECT_ID=... \
  --dart-define=FIREBASE_AUTH_DOMAIN=... \
  --dart-define=FIREBASE_STORAGE_BUCKET=...
```

O build final deve ser gerado apenas quando a aplicação estiver pronta:

```bash
flutter build apk --debug
```

## Configurar Firebase

1. Abra o [Firebase Console](https://console.firebase.google.com/).
2. Crie ou selecione o projeto **Bolso Jovem**.
3. Ative **Authentication > Sign-in method > Email/password**.
4. Crie o **Cloud Firestore**.
5. Registre o app Android e adicione o arquivo `google-services.json` em `android/app/`.
6. Registre o app Web e use os valores em `--dart-define`.
7. Crie os índices solicitados pelo Firestore caso as consultas com `where + orderBy` peçam.

## Coleções Firestore

`users`

- `name`, `email`, `profileType`, `goal`, `monthlySavingTarget`, `hasAllowance`
- `balance`, `xp`, `level`, `streakDays`, `isPro`
- `createdAt`, `updatedAt`

`transactions`

- `userId`, `type`, `category`, `description`, `amount`, `date`, `createdAt`

`goals`

- `userId`, `title`, `targetAmount`, `currentAmount`, `deadline`, `category`, `createdAt`, `updatedAt`

`tasks`

- `userId`, `title`, `description`, `rewardAmount`, `status`, `createdAt`, `updatedAt`

`lessons`

- `title`, `description`, `content`, `example`, `xpReward`, `order`

`userLessons`

- `userId`, `lessonId`, `completed`, `completedAt`

`quizzes/financial-basics`

- `questions`: lista com `question`, `options`, `correctIndex`

`badges`

- `userId`, `badgeType`, `title`, `unlockedAt`

## Conteúdo Inicial

Cadastre lições na coleção `lessons` e o quiz no documento `quizzes/financial-basics`. Exemplo de pergunta:

```json
{
  "question": "Qual é a melhor atitude ao receber mesada?",
  "options": [
    "Gastar tudo no mesmo dia",
    "Separar uma parte para guardar",
    "Emprestar tudo para amigos",
    "Ignorar o dinheiro"
  ],
  "correctIndex": 1
}
```

## Regras Firestore Sugeridas

```js
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function signedIn() {
      return request.auth != null;
    }

    function ownsDocument() {
      return signedIn() && resource.data.userId == request.auth.uid;
    }

    function willOwnDocument() {
      return signedIn() && request.resource.data.userId == request.auth.uid;
    }

    match /users/{userId} {
      allow read, update, delete: if signedIn() && request.auth.uid == userId;
      allow create: if signedIn() && request.auth.uid == userId;
    }

    match /transactions/{docId} {
      allow read, update, delete: if ownsDocument();
      allow create: if willOwnDocument();
    }

    match /goals/{docId} {
      allow read, update, delete: if ownsDocument();
      allow create: if willOwnDocument();
    }

    match /tasks/{docId} {
      allow read, update, delete: if ownsDocument();
      allow create: if willOwnDocument();
    }

    match /userLessons/{docId} {
      allow read, update, delete: if ownsDocument();
      allow create: if willOwnDocument();
    }

    match /badges/{docId} {
      allow read: if ownsDocument();
      allow create, update, delete: if willOwnDocument();
    }

    match /lessons/{docId} {
      allow read: if signedIn();
      allow write: if false;
    }

    match /quizzes/{docId} {
      allow read: if signedIn();
      allow write: if false;
    }
  }
}
```

## Validação

Comando já validado:

```bash
dart analyze lib
```

Resultado: `No issues found!`
