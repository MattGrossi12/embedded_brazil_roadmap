// Internacionalização: português (padrão), inglês e espanhol.
// Textos estáticos usam data-i18n="chave" (textContent) e
// data-i18n-attr="atributo:chave;atributo2:chave2".

const STORAGE_KEY = 'ebr.lang';
export const LANGS = ['pt', 'en', 'es'];
const LOCALES = { pt: 'pt-BR', en: 'en-US', es: 'es-MX' };

const DICT = {
  pt: {
    'meta.title': 'Embedded Brazil Roadmap',
    'nav.map': 'Mapa',
    'nav.search': 'Buscar empresas',
    'nav.about': 'Sobre',
    'lang.group': 'Idioma',
    'lang.pt': 'Português (Brasil)',
    'lang.en': 'English (Inglês)',
    'lang.es': 'Español (Espanhol)',
    'hero.kicker': 'Sistemas embarcados · FPGA · Hardware',
    'hero.lead': 'Um mapa interativo das empresas e centros de pesquisa que desenvolvem sistemas embarcados no Brasil. Navegue por região, estado e cidade, ou busque direto pelo nome.',
    'draft.banner': 'Rascunho do front-end: as empresas exibidas são fictícias e servem apenas para visualizar o layout.',
    'map.aria': 'Mapa interativo do Brasil por regiões, estados e cidades',
    'map.back': 'Voltar',
    'map.hint.country': 'Clique em uma região para explorar seus estados',
    'map.hint.region': 'Clique em um estado para ver suas cidades',
    'map.hint.state': 'Clique em uma cidade ou região para listar as empresas',
    'map.hint.unit': 'Clique no nome de uma empresa para ver os detalhes',
    'map.hint.back': 'Botão direito do mouse: voltar um nível',
    'map.loading': 'Carregando mapa…',
    'map.error': 'Não foi possível carregar o mapa. Recarregue a página.',
    'crumb.brazil': 'Brasil',
    'crumb.aria': 'Navegação do mapa',
    'legend.title': 'Regiões',
    'legend.city': 'Cidade com 500 mil+ habitantes',
    'legend.group': 'Região (agrupamento de cidades)',
    'region.N': 'Norte',
    'region.NE': 'Nordeste',
    'region.CO': 'Centro-Oeste',
    'region.SE': 'Sudeste',
    'region.S': 'Sul',
    'unit.group': 'Região de {name}',
    'count.companies.one': '{n} empresa',
    'count.companies.other': '{n} empresas',
    'count.states.one': '{n} estado',
    'count.states.other': '{n} estados',
    'count.munis.one': '{n} município',
    'count.munis.other': '{n} municípios',
    'panel.country.title': 'Brasil',
    'panel.country.text': 'O mapa está dividido nas cinco regiões do país. Escolha uma região no mapa ou na lista abaixo.',
    'panel.regions': 'Regiões',
    'panel.states': 'Estados',
    'panel.units': 'Cidades e regiões',
    'panel.companies': 'Empresas',
    'panel.population': 'População (Censo 2022)',
    'panel.inhabitants': '{n} habitantes',
    'panel.munis': 'Municípios incluídos',
    'panel.empty': 'Nenhuma empresa cadastrada aqui ainda.',
    'panel.groupNote': 'Agrupamento de municípios vizinhos que, juntos, somam pelo menos 500 mil habitantes. O nome vem da maior cidade do núcleo.',
    'panel.cityNote': 'Município com mais de 500 mil habitantes.',
    'panel.showMunis': 'Ver municípios',
    'search.title': 'Buscar empresas',
    'search.text': 'Filtre por nome, estado e área de atuação.',
    'search.name': 'Nome da empresa',
    'search.name.ph': 'Ex.: sensores, Campinas…',
    'search.state': 'Estado',
    'search.state.all': 'Todos os estados',
    'search.area': 'Área de atuação',
    'search.area.all': 'Todas as áreas',
    'search.clear': 'Limpar filtros',
    'search.count.one': '{n} empresa encontrada',
    'search.count.other': '{n} empresas encontradas',
    'search.none': 'Nenhuma empresa encontrada com esses filtros.',
    'search.more': 'Mostrar mais',
    'company.legalName': 'Razão social',
    'company.cnpj': 'CNPJ',
    'company.location': 'Localização',
    'company.mapUnit': 'Região no mapa',
    'company.area': 'Área de atuação',
    'company.segment': 'Segmento / especialidade',
    'company.unitType': 'Tipo de unidade',
    'company.fpga': 'Trabalha com FPGA',
    'company.size': 'Porte',
    'company.description': 'Descrição',
    'company.links': 'Links',
    'company.site': 'Site',
    'company.viewOnMap': 'Ver no mapa',
    'company.close': 'Fechar',
    'company.classe': 'Classificação',
    'company.noLocation': 'Localização não informada',
    'panel.noUnit': 'Empresas sem cidade identificada',
    'panel.noLocation': '{n} registros sem estado definido aparecem apenas na busca.',
    'search.state.none': 'Sem localização definida',
    'footer.updated': 'Base atualizada em {date} · {n} registros',
    'class.comercial': 'Empresa que desenvolve soluções para comercializar',
    'class.fabricante': 'Fabricante de produtos com soluções próprias',
    'class.pesquisa_publica': 'Centro de pesquisa público',
    'class.pesquisa_privada': 'Centro de pesquisa privado',
    'class.pdi': 'Centro ligado a PD&I (sem fins lucrativos necessariamente)',
    'class.candidata': 'Candidata / a classificar',
    'common.yes': 'Sim',
    'common.no': 'Não',
    'common.na': 'Não informado',
    'area.produto_proprio': 'Produto próprio',
    'area.desenvolvimento': 'Desenvolvimento (firmware/hardware)',
    'area.fabricacao_ems': 'Fabricação / EMS',
    'area.ict': 'ICT / Instituto de P&D',
    'area.eletronica_ampla': 'Desenvolvimento eletrônico amplo',
    'area.candidata': 'Candidata (embarcados / adjacente)',
    'size.micro': 'Micro',
    'size.pequena': 'Pequena',
    'size.media': 'Média',
    'size.grande': 'Grande',
    'size.multinacional': 'Multinacional',
    'size.desconhecido': 'Desconhecido',
    'about.title': 'Sobre o projeto',
    'about.p1': 'O Embedded Brazil Roadmap reúne empresas, fabricantes e instituições de pesquisa que atuam com sistemas embarcados, firmware, hardware e FPGA no Brasil, organizados geograficamente.',
    'about.p2': 'Para manter o mapa legível, cidades com menos de 500 mil habitantes são agrupadas com municípios vizinhos até que o conjunto alcance pelo menos 500 mil pessoas. Cada agrupamento recebe o nome da maior cidade do seu núcleo.',
    'about.sources': 'Fontes: malhas territoriais e Censo 2022 do IBGE; base de empresas compilada pelo projeto.',
    'footer.madeBy': 'Feito por',
    'footer.repo': 'Código no GitHub',
    'footer.profile': 'Perfil no GitHub',
    'signature': 'Feito por: Matheus Grossi',
  },
  en: {
    'meta.title': 'Embedded Brazil Roadmap',
    'nav.map': 'Map',
    'nav.search': 'Find companies',
    'nav.about': 'About',
    'lang.group': 'Language',
    'lang.pt': 'Português (Portuguese)',
    'lang.en': 'English',
    'lang.es': 'Español (Spanish)',
    'hero.kicker': 'Embedded systems · FPGA · Hardware',
    'hero.lead': 'An interactive map of the companies and research centers developing embedded systems in Brazil. Browse by region, state and city, or search by name.',
    'draft.banner': 'Front-end draft: the companies shown are fictitious and only illustrate the layout.',
    'map.aria': 'Interactive map of Brazil by region, state and city',
    'map.back': 'Back',
    'map.hint.country': 'Click a region to explore its states',
    'map.hint.region': 'Click a state to see its cities',
    'map.hint.state': 'Click a city or region to list its companies',
    'map.hint.unit': 'Click a company name to see its details',
    'map.hint.back': 'Right-click: go up one level',
    'map.loading': 'Loading map…',
    'map.error': 'The map could not be loaded. Please reload the page.',
    'crumb.brazil': 'Brazil',
    'crumb.aria': 'Map navigation',
    'legend.title': 'Regions',
    'legend.city': 'City with 500k+ inhabitants',
    'legend.group': 'Region (group of cities)',
    'region.N': 'North',
    'region.NE': 'Northeast',
    'region.CO': 'Central-West',
    'region.SE': 'Southeast',
    'region.S': 'South',
    'unit.group': '{name} region',
    'count.companies.one': '{n} company',
    'count.companies.other': '{n} companies',
    'count.states.one': '{n} state',
    'count.states.other': '{n} states',
    'count.munis.one': '{n} municipality',
    'count.munis.other': '{n} municipalities',
    'panel.country.title': 'Brazil',
    'panel.country.text': 'The map is divided into the five regions of the country. Pick a region on the map or in the list below.',
    'panel.regions': 'Regions',
    'panel.states': 'States',
    'panel.units': 'Cities and regions',
    'panel.companies': 'Companies',
    'panel.population': 'Population (2022 Census)',
    'panel.inhabitants': '{n} inhabitants',
    'panel.munis': 'Municipalities included',
    'panel.empty': 'No companies listed here yet.',
    'panel.groupNote': 'A group of neighboring municipalities that together reach at least 500,000 inhabitants. It is named after the largest city at its core.',
    'panel.cityNote': 'Municipality with more than 500,000 inhabitants.',
    'panel.showMunis': 'Show municipalities',
    'search.title': 'Find companies',
    'search.text': 'Filter by name, state and field of activity.',
    'search.name': 'Company name',
    'search.name.ph': 'e.g. sensors, Campinas…',
    'search.state': 'State',
    'search.state.all': 'All states',
    'search.area': 'Field of activity',
    'search.area.all': 'All fields',
    'search.clear': 'Clear filters',
    'search.count.one': '{n} company found',
    'search.count.other': '{n} companies found',
    'search.none': 'No companies match these filters.',
    'search.more': 'Show more',
    'company.legalName': 'Legal name',
    'company.cnpj': 'CNPJ (tax ID)',
    'company.location': 'Location',
    'company.mapUnit': 'Map region',
    'company.area': 'Field of activity',
    'company.segment': 'Segment / specialty',
    'company.unitType': 'Site type',
    'company.fpga': 'Works with FPGA',
    'company.size': 'Size',
    'company.description': 'Description',
    'company.links': 'Links',
    'company.site': 'Website',
    'company.viewOnMap': 'Show on map',
    'company.close': 'Close',
    'company.classe': 'Classification',
    'company.noLocation': 'Location not provided',
    'panel.noUnit': 'Companies with no identified city',
    'panel.noLocation': '{n} records without a state are only available in the search.',
    'search.state.none': 'No location',
    'footer.updated': 'Database updated on {date} · {n} records',
    'class.comercial': 'Company developing solutions to sell',
    'class.fabricante': 'Manufacturer using its own solutions',
    'class.pesquisa_publica': 'Public research center',
    'class.pesquisa_privada': 'Private research center',
    'class.pdi': 'R&D-linked center (not necessarily for profit)',
    'class.candidata': 'Candidate / to be classified',
    'common.yes': 'Yes',
    'common.no': 'No',
    'common.na': 'Not available',
    'area.produto_proprio': 'Own products',
    'area.desenvolvimento': 'Development (firmware/hardware)',
    'area.fabricacao_ems': 'Manufacturing / EMS',
    'area.ict': 'Research institute (R&D)',
    'area.eletronica_ampla': 'Broad electronics development',
    'area.candidata': 'Candidate (embedded / adjacent)',
    'size.micro': 'Micro',
    'size.pequena': 'Small',
    'size.media': 'Medium',
    'size.grande': 'Large',
    'size.multinacional': 'Multinational',
    'size.desconhecido': 'Unknown',
    'about.title': 'About the project',
    'about.p1': 'Embedded Brazil Roadmap gathers companies, manufacturers and research institutions working with embedded systems, firmware, hardware and FPGA in Brazil, organized geographically.',
    'about.p2': 'To keep the map readable, cities with fewer than 500,000 inhabitants are grouped with neighboring municipalities until the group reaches at least 500,000 people. Each group is named after the largest city at its core.',
    'about.sources': 'Sources: IBGE territorial meshes and 2022 Census; company database compiled by the project.',
    'footer.madeBy': 'Made by',
    'footer.repo': 'Code on GitHub',
    'footer.profile': 'GitHub profile',
    'signature': 'Made by: Matheus Grossi',
  },
  es: {
    'meta.title': 'Embedded Brazil Roadmap',
    'nav.map': 'Mapa',
    'nav.search': 'Buscar empresas',
    'nav.about': 'Acerca de',
    'lang.group': 'Idioma',
    'lang.pt': 'Português (Portugués)',
    'lang.en': 'English (Inglés)',
    'lang.es': 'Español',
    'hero.kicker': 'Sistemas embebidos · FPGA · Hardware',
    'hero.lead': 'Un mapa interactivo de las empresas y centros de investigación que desarrollan sistemas embebidos en Brasil. Navega por región, estado y ciudad, o busca directamente por nombre.',
    'draft.banner': 'Borrador del front-end: las empresas mostradas son ficticias y solo ilustran el diseño.',
    'map.aria': 'Mapa interactivo de Brasil por regiones, estados y ciudades',
    'map.back': 'Volver',
    'map.hint.country': 'Haz clic en una región para explorar sus estados',
    'map.hint.region': 'Haz clic en un estado para ver sus ciudades',
    'map.hint.state': 'Haz clic en una ciudad o región para listar las empresas',
    'map.hint.unit': 'Haz clic en el nombre de una empresa para ver los detalles',
    'map.hint.back': 'Clic derecho: volver un nivel',
    'map.loading': 'Cargando mapa…',
    'map.error': 'No se pudo cargar el mapa. Recarga la página.',
    'crumb.brazil': 'Brasil',
    'crumb.aria': 'Navegación del mapa',
    'legend.title': 'Regiones',
    'legend.city': 'Ciudad con más de 500 mil habitantes',
    'legend.group': 'Región (agrupación de ciudades)',
    'region.N': 'Norte',
    'region.NE': 'Nordeste',
    'region.CO': 'Centro-Oeste',
    'region.SE': 'Sudeste',
    'region.S': 'Sur',
    'unit.group': 'Región de {name}',
    'count.companies.one': '{n} empresa',
    'count.companies.other': '{n} empresas',
    'count.states.one': '{n} estado',
    'count.states.other': '{n} estados',
    'count.munis.one': '{n} municipio',
    'count.munis.other': '{n} municipios',
    'panel.country.title': 'Brasil',
    'panel.country.text': 'El mapa está dividido en las cinco regiones del país. Elige una región en el mapa o en la lista de abajo.',
    'panel.regions': 'Regiones',
    'panel.states': 'Estados',
    'panel.units': 'Ciudades y regiones',
    'panel.companies': 'Empresas',
    'panel.population': 'Población (Censo 2022)',
    'panel.inhabitants': '{n} habitantes',
    'panel.munis': 'Municipios incluidos',
    'panel.empty': 'Todavía no hay empresas registradas aquí.',
    'panel.groupNote': 'Agrupación de municipios vecinos que juntos suman al menos 500 mil habitantes. El nombre corresponde a la mayor ciudad de su núcleo.',
    'panel.cityNote': 'Municipio con más de 500 mil habitantes.',
    'panel.showMunis': 'Ver municipios',
    'search.title': 'Buscar empresas',
    'search.text': 'Filtra por nombre, estado y área de actuación.',
    'search.name': 'Nombre de la empresa',
    'search.name.ph': 'Ej.: sensores, Campinas…',
    'search.state': 'Estado',
    'search.state.all': 'Todos los estados',
    'search.area': 'Área de actuación',
    'search.area.all': 'Todas las áreas',
    'search.clear': 'Limpiar filtros',
    'search.count.one': '{n} empresa encontrada',
    'search.count.other': '{n} empresas encontradas',
    'search.none': 'Ninguna empresa coincide con estos filtros.',
    'search.more': 'Mostrar más',
    'company.legalName': 'Razón social',
    'company.cnpj': 'CNPJ (ID fiscal)',
    'company.location': 'Ubicación',
    'company.mapUnit': 'Región en el mapa',
    'company.area': 'Área de actuación',
    'company.segment': 'Segmento / especialidad',
    'company.unitType': 'Tipo de unidad',
    'company.fpga': 'Trabaja con FPGA',
    'company.size': 'Tamaño',
    'company.description': 'Descripción',
    'company.links': 'Enlaces',
    'company.site': 'Sitio web',
    'company.viewOnMap': 'Ver en el mapa',
    'company.close': 'Cerrar',
    'company.classe': 'Clasificación',
    'company.noLocation': 'Ubicación no informada',
    'panel.noUnit': 'Empresas sin ciudad identificada',
    'panel.noLocation': '{n} registros sin estado definido solo aparecen en la búsqueda.',
    'search.state.none': 'Sin ubicación definida',
    'footer.updated': 'Base actualizada el {date} · {n} registros',
    'class.comercial': 'Empresa que desarrolla soluciones para comercializar',
    'class.fabricante': 'Fabricante de productos con soluciones propias',
    'class.pesquisa_publica': 'Centro de investigación público',
    'class.pesquisa_privada': 'Centro de investigación privado',
    'class.pdi': 'Centro vinculado a I+D+i (no necesariamente con fines de lucro)',
    'class.candidata': 'Candidata / por clasificar',
    'common.yes': 'Sí',
    'common.no': 'No',
    'common.na': 'No disponible',
    'area.produto_proprio': 'Producto propio',
    'area.desenvolvimento': 'Desarrollo (firmware/hardware)',
    'area.fabricacao_ems': 'Fabricación / EMS',
    'area.ict': 'Instituto de investigación (I+D)',
    'area.eletronica_ampla': 'Desarrollo electrónico amplio',
    'area.candidata': 'Candidata (embebidos / adyacente)',
    'size.micro': 'Micro',
    'size.pequena': 'Pequeña',
    'size.media': 'Mediana',
    'size.grande': 'Grande',
    'size.multinacional': 'Multinacional',
    'size.desconhecido': 'Desconocido',
    'about.title': 'Acerca del proyecto',
    'about.p1': 'Embedded Brazil Roadmap reúne empresas, fabricantes e instituciones de investigación que trabajan con sistemas embebidos, firmware, hardware y FPGA en Brasil, organizados geográficamente.',
    'about.p2': 'Para mantener el mapa legible, las ciudades con menos de 500 mil habitantes se agrupan con municipios vecinos hasta que el conjunto alcanza al menos 500 mil personas. Cada agrupación lleva el nombre de la mayor ciudad de su núcleo.',
    'about.sources': 'Fuentes: mallas territoriales y Censo 2022 del IBGE; base de empresas compilada por el proyecto.',
    'footer.madeBy': 'Hecho por',
    'footer.repo': 'Código en GitHub',
    'footer.profile': 'Perfil en GitHub',
    'signature': 'Hecho por: Matheus Grossi',
  },
};

let current = 'pt';
const plural = {};

export function getLang() {
  return current;
}

export function locale() {
  return LOCALES[current];
}

/** Existe tradução para a chave (em qualquer idioma)? */
export function has(key) {
  return key in DICT[current] || key in DICT.pt;
}

/** Traduz se houver chave; senão usa o texto de reserva (ex.: rótulo vindo do CSV). */
export function tOr(key, fallback) {
  return has(key) ? t(key) : fallback ?? key;
}

export function t(key, vars) {
  let s = DICT[current][key] ?? DICT.pt[key] ?? key;
  if (vars) s = s.replace(/\{(\w+)\}/g, (_, k) => (k in vars ? vars[k] : `{${k}}`));
  return s;
}

/** Texto com plural: usa as chaves `<base>.one` / `<base>.other`. */
export function tn(base, n) {
  plural[current] ??= new Intl.PluralRules(LOCALES[current]);
  const form = plural[current].select(n) === 'one' ? 'one' : 'other';
  return t(`${base}.${form}`, { n: fmtNumber(n) });
}

export function fmtNumber(n) {
  return new Intl.NumberFormat(LOCALES[current]).format(n);
}

export function applyStatic(root = document) {
  root.querySelectorAll('[data-i18n]').forEach((el) => {
    el.textContent = t(el.dataset.i18n);
  });
  root.querySelectorAll('[data-i18n-attr]').forEach((el) => {
    for (const pair of el.dataset.i18nAttr.split(';')) {
      const [attr, key] = pair.split(':').map((s) => s.trim());
      if (attr && key) el.setAttribute(attr, t(key));
    }
  });
  document.title = t('meta.title');
}

export function setLang(lang) {
  if (!LANGS.includes(lang)) return;
  current = lang;
  try {
    localStorage.setItem(STORAGE_KEY, lang);
  } catch {
    /* armazenamento indisponível (modo privado): ignora */
  }
  document.documentElement.lang = LOCALES[lang];
  applyStatic();
  document.dispatchEvent(new CustomEvent('langchange', { detail: { lang } }));
}

export function initLang() {
  let lang = null;
  try {
    lang = localStorage.getItem(STORAGE_KEY);
  } catch {
    /* ignora */
  }
  if (!LANGS.includes(lang)) {
    const nav = (navigator.language || 'pt').slice(0, 2).toLowerCase();
    lang = LANGS.includes(nav) ? nav : 'pt';
  }
  current = lang;
  document.documentElement.lang = LOCALES[lang];
  applyStatic();
}
