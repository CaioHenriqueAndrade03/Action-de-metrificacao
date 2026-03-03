# Qlty Analysis Action

GitHub Action para executar o **Qlty** e analisar qualidade de código, gerando métricas, notas (A–E) e aplicando *Quality Gate* no pipeline.

## O que essa Action faz

- Instala o Qlty automaticamente  
- Analisa múltiplas linguagens  
- Gera relatório no resumo do GitHub Actions  
- Exporta relatório JSON como artifact  
- Permite configurar nota mínima (Quality Gate)  
## Uso Básico

```yaml

- name: Run Qlty Analysis
  uses: action-qlty-step@v1
  with:
    minimum_grade: "B"
    fails_in_bad_grade: "true"
    include_test: "false"
```
## Inputs disponiveis

| Input                | Descrição                                         | Obrigatório | Default |
| -------------------- | ------------------------------------------------- | ----------- | ------- |
| `working_directory`  | Diretório onde o código está localizado           | Não         | `.`     |
| `minimum_grade`      | Nota mínima aceitável (A, B, C, D, E)             | Não         | `C`     |
| `fails_in_bad_grade` | Falha o pipeline se a nota for menor que a mínima | Não         | `false` |
| `include_test`       | Inclui arquivos de teste na análise               | Não         | `false` |

## Sistema de Notas
A nota final é determinada pelo pior rating entre:
- Maintainability
- Reliability
- Security
- Duplication

### Maintainability Rating

| Grade | Technical Debt Ratio  |
| ----- | --------------------- |
| A     | ≤ 5%                  |
| B     | ≤ 10%                 |
| C     | ≤ 20%                 |
| D     | ≤ 50%                 |
| E     | > 50%                 |
### Duplication Rating

| Grade | Duplication Density |
| ----- | ------------------- |
| A     | ≤ 10%               |
| B     | ≤ 15%               |
| C     | ≤ 25%               |
| D     | ≤ 40%               |
| E     | > 40%               |
### Reliability Rating

| Grade | Critério                       |
| ----- | ------------------------------ |
| A     | Nenhum bug crítico encontrado  |
| E     | Bugs críticos detectados       |
### Security Rating

| Grade | Critério                            |
| ----- | ----------------------------------- |
| A     | Nenhuma vulnerabilidade encontrada  |
| E     | Vulnerabilidades detectadas         |

## Linguagens suportadas

- Go
- Python
- Java / Kotlin
- JavaScript / TypeScript
- Shell
- SQL