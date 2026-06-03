const {
  getAccessToken,
  getGlobalDefaultAccount,
} = require("firebase-tools/lib/auth");

const projectId = "bolso-jovem-app";
const baseUrl = `https://firestore.googleapis.com/v1/projects/${projectId}/databases/(default)/documents`;

const lessons = [
  {
    id: "l1",
    title: "O que é dinheiro?",
    description: "Entenda como o dinheiro ajuda nas trocas do dia a dia.",
    content:
      "Dinheiro é uma forma de trocar valor. Ele facilita comprar produtos, pagar serviços e planejar escolhas.",
    example:
      "Se você recebe mesada, pode separar uma parte para usar agora e outra para guardar.",
    xpReward: 30,
    order: 1,
  },
  {
    id: "l2",
    title: "Querer e precisar",
    description: "Aprenda a diferenciar desejo de necessidade.",
    content:
      "Necessidade é algo importante para sua rotina. Vontade é algo legal, mas pode esperar.",
    example:
      "Transporte para estudar é necessidade. Uma compra por impulso geralmente é vontade.",
    xpReward: 30,
    order: 2,
  },
  {
    id: "l3",
    title: "Como controlar gastos",
    description: "Use registros simples para saber para onde sua grana foi.",
    content:
      "Anotar entradas e saídas mostra padrões e ajuda a evitar gastos por impulso.",
    example:
      "Ao perceber que todo lanche caro pesa no mês, você pode alternar com opções mais baratas.",
    xpReward: 35,
    order: 3,
  },
  {
    id: "l4",
    title: "Como criar uma meta",
    description: "Transforme sonhos em valores e prazos.",
    content:
      "Uma meta financeira precisa de objetivo, valor alvo, valor atual e prazo.",
    example: "Para juntar R$ 600 em 6 meses, tente guardar R$ 100 por mês.",
    xpReward: 35,
    order: 4,
  },
  {
    id: "l5",
    title: "Reserva de emergência",
    description: "Guarde uma parte para imprevistos.",
    content:
      "Reserva é dinheiro separado para situações inesperadas. Ela dá mais tranquilidade para decidir.",
    example:
      "Se um material de estudo aparece de surpresa, a reserva evita bagunçar suas metas.",
    xpReward: 40,
    order: 5,
  },
];

const questions = [
  {
    question: "Qual é a melhor atitude ao receber mesada?",
    options: [
      "Gastar tudo no mesmo dia",
      "Separar uma parte para guardar",
      "Emprestar tudo para amigos",
      "Ignorar o dinheiro",
    ],
    correctIndex: 1,
  },
  {
    question: "O que é uma meta financeira?",
    options: [
      "Um objetivo para usar melhor o dinheiro",
      "Uma dívida",
      "Um gasto sem controle",
      "Um imposto",
    ],
    correctIndex: 0,
  },
  {
    question: "Qual gasto parece mais uma necessidade?",
    options: [
      "Transporte para estudar",
      "Skin de jogo",
      "Lanche caro todo dia",
      "Assinatura que não uso",
    ],
    correctIndex: 0,
  },
  {
    question: "Para que serve registrar gastos?",
    options: [
      "Para entender hábitos",
      "Para perder dinheiro",
      "Para esconder compras",
      "Para pagar imposto",
    ],
    correctIndex: 0,
  },
  {
    question: "O que é reserva de emergência?",
    options: [
      "Dinheiro para imprevistos",
      "Dinheiro para gastar tudo",
      "Um cupom",
      "Uma compra parcelada",
    ],
    correctIndex: 0,
  },
];

function value(input) {
  if (typeof input === "string") return { stringValue: input };
  if (typeof input === "number" && Number.isInteger(input)) {
    return { integerValue: String(input) };
  }
  if (typeof input === "number") return { doubleValue: input };
  if (typeof input === "boolean") return { booleanValue: input };
  if (Array.isArray(input)) return { arrayValue: { values: input.map(value) } };
  if (input && typeof input === "object") {
    return {
      mapValue: {
        fields: Object.fromEntries(
          Object.entries(input).map(([key, item]) => [key, value(item)]),
        ),
      },
    };
  }
  return { nullValue: null };
}

function fields(data) {
  return Object.fromEntries(
    Object.entries(data).map(([key, item]) => [key, value(item)]),
  );
}

async function patchDocument(token, path, data) {
  const response = await fetch(`${baseUrl}/${path}`, {
    method: "PATCH",
    headers: {
      Authorization: `Bearer ${token}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({ fields: fields(data) }),
  });

  if (!response.ok) {
    const text = await response.text();
    throw new Error(`${path}: ${response.status} ${text}`);
  }
}

async function main() {
  const account = getGlobalDefaultAccount();
  if (!account?.tokens?.refresh_token) {
    throw new Error("Firebase CLI não possui uma conta padrão autenticada.");
  }
  const auth = await getAccessToken(account.tokens.refresh_token, []);
  const token = auth.access_token;

  for (const lesson of lessons) {
    const { id, ...data } = lesson;
    await patchDocument(token, `lessons/${id}`, data);
  }

  await patchDocument(token, "quizzes/financial-basics", {
    title: "Fundamentos financeiros",
    questions,
  });

  console.log(
    `Seed concluído: ${lessons.length} lições e ${questions.length} perguntas.`,
  );
}

main().catch((error) => {
  console.error(error.message);
  process.exit(1);
});
