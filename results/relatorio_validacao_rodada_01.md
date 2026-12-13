# Relatório de validação digital — rodada 01

Fonte de dados: C:\Users\Matheus Grossi\Downloads\base_embarcados_brasil_fundida_cnpj_r83.csv

## Cobertura

- Registros na base: 4950
- Registros pesquisados e consolidados: 4950
- Registros ainda não pesquisados nesta rodada: 0
- Lotes consolidados: lote_01.jsonl, lote_02.jsonl, lote_03.jsonl, lote_04.jsonl, lote_05.jsonl, lote_06.jsonl, lote_07.jsonl, lote_08.jsonl, lote_09.jsonl, lote_10.jsonl, lote_11.jsonl, lote_12.jsonl, lote_13.jsonl, lote_14.jsonl, lote_15.jsonl, lote_16.jsonl, lote_17.jsonl, lote_18.jsonl, lote_19.jsonl, lote_20.jsonl, lote_21.jsonl, lote_22.jsonl, lote_23.jsonl, lote_24.jsonl, lote_25.jsonl, lote_26.jsonl, lote_27.jsonl, lote_28.jsonl, lote_29.jsonl, lote_30.jsonl, lote_31.jsonl, lote_32.jsonl, lote_33.jsonl, lote_34.jsonl, lote_35.jsonl, lote_36.jsonl, lote_37.jsonl, lote_38.jsonl, lote_39.jsonl, lote_40.jsonl, lote_41.jsonl, lote_42.jsonl, lote_43.jsonl, lote_44.jsonl, lote_45.jsonl, lote_46.jsonl, lote_47.jsonl, lote_48.jsonl, lote_49.jsonl, lote_50.jsonl, lote_51.jsonl, lote_52.jsonl, lote_53.jsonl, lote_54.jsonl, lote_55.jsonl, lote_56.jsonl, lote_57.jsonl, lote_58.jsonl, lote_59.jsonl, lote_60.jsonl, lote_61.jsonl, lote_62.jsonl, lote_63.jsonl, lote_64.jsonl, lote_65.jsonl, lote_66.jsonl, lote_67.jsonl, lote_68.jsonl, lote_69.jsonl, lote_70.jsonl, lote_71.jsonl, lote_72.jsonl, lote_73.jsonl, lote_74.jsonl, lote_75.jsonl, lote_76.jsonl, lote_77.jsonl, lote_78.jsonl, lote_79.jsonl, lote_80.jsonl, lote_81.jsonl, lote_82.jsonl, lote_83.jsonl, lote_84.jsonl, lote_85.jsonl, lote_86.jsonl, lote_87.jsonl, lote_88.jsonl, lote_89.jsonl, lote_90.jsonl, lote_91.jsonl, lote_92.jsonl, lote_93.jsonl, lote_94.jsonl, lote_95.jsonl, lote_96.jsonl, lote_97.jsonl, lote_98.jsonl, lote_99.jsonl
- IDs duplicados entre resultados: 0

## Resultados dos lotes pesquisados

- Identidade digital: {"Sim":454,"Parcial":3680,"Não":816}
- Divergência registrada: 4484
- Marca de microeletrônica: 95
- Marca de automação industrial com instalações elétricas ou painéis: 34
- Comprimento das descrições atualizadas: 13–200 caracteres

## Critérios aplicados

- Identidade “Sim” exige correspondência clara entre a página e a empresa. “Parcial” registra confirmação da organização ou marca, mas vínculo inconclusivo com CNPJ, unidade ou atividade específica. “Não” registra ausência de correspondência inequívoca.
- Microeletrônica: evidência de semicondutores, circuitos integrados, chips, MEMS, encapsulamento ou P&D diretamente relacionado.
- Automação industrial: a marca só é “Sim” quando há evidência de automação industrial e também de instalações elétricas, comissionamento elétrico ou fabricação de painéis elétricos industriais.
- As descrições novas têm no máximo 200 caracteres e foram gravadas em coluna separada para preservar a descrição original.

## Limitações

Todos os 99 lotes foram entregues e consolidados. Em muitos registros, a fonte confirma a organização ou marca, mas não comprova integralmente CNPJ, unidade local e atividade; nesses casos, a identidade ficou “Parcial” ou “Não” e a lacuna foi registrada. URLs herdadas da base não devem ser interpretadas como revalidação independente quando a evidência da linha indicar essa limitação. As fontes e divergências ficam registradas por linha no CSV enriquecido.
