export const palette = [
  ['Amarillo pastel','#f1e58f'],['Azul empolvado','#a2bddc'],['Azul floral','#90b4d9'],['Rosa empolvado','#d9b3ab'],['Azul eléctrico','#1645db'],['Azul hielo','#c0d6df'],['Azul marino','#182444'],['Verde esmeralda','#00634f'],['Rosa floral','#e17c9a'],['Rosa pálido','#e7b6c8'],['Verde azulado','#076273'],
  ['Blanco','#ffffff'],['Crema','#e7d9bd'],['Avena','#c4ae91'],['Beige','#d1b992'],
  ['Dorado','#c6a044'],['Burdeos','#800020'],['Miel','#caa364'],['Amarillo','#edca55'],['Naranja','#e08a42'],['Terracota','#b47761'],
  ['Rojo','#c85050'],['Rosa','#d8ada5'],['Fucsia','#c74c8d'],['Lila','#b6a0cb'],
  ['Morado','#80629c'],['Celeste','#93bdd5'],['Azul','#4476ab'],['Marino','#283c58'],
  ['Lima','#c8f500'],['Verde petróleo','#073f3c'],['Salvia','#91a38d'],['Verde','#4c855c'],['Marrón','#805c45'],['Gris','#969b9a'],['Negro','#262b2b'],
] as const;
export const colorHex = (name: string) => palette.find(([label]) => label === name)?.[1] ?? '#d4d6ce';
