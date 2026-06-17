import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

const conditions = [
  {
    name: 'Asma',
    description:
      'Enfermedad crónica de las vías respiratorias caracterizada por inflamación y estrechamiento bronquial, que causa episodios recurrentes de sibilancias, disnea y tos.',
  },
  {
    name: 'Prematuridad',
    description:
      'Condición de los recién nacidos antes de las 37 semanas de gestación, asociada a inmadurez de órganos y mayor riesgo de complicaciones neonatales.',
  },
  {
    name: 'Alergias respiratorias',
    description:
      'Respuesta inmunitaria exagerada ante alérgenos inhalados como polen, ácaros o epitelio animal, que provoca rinitis alérgica, conjuntivitis y puede desencadenar asma.',
  },
  {
    name: 'Broncodisplasia pulmonar',
    description:
      'Enfermedad pulmonar crónica que se desarrolla principalmente en prematuros que requirieron ventilación mecánica u oxigenoterapia prolongada, con alteración del desarrollo alveolar.',
  },
  {
    name: 'Cardiopatía congénita',
    description:
      'Malformación estructural del corazón o de los grandes vasos presente desde el nacimiento, que puede afectar el flujo sanguíneo y requerir intervención quirúrgica o percutánea.',
  },
  {
    name: 'Inmunodeficiencia',
    description:
      'Estado en que el sistema inmunitario no funciona adecuadamente, aumentando la susceptibilidad a infecciones recurrentes, graves o causadas por gérmenes oportunistas.',
  },
];

async function main() {
  console.log('Seeding conditions...');

  for (const condition of conditions) {
    await prisma.condition.upsert({
      where: { name: condition.name },
      update: { description: condition.description },
      create: condition,
    });
  }

  console.log(`✓ ${conditions.length} conditions seeded successfully.`);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });