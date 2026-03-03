# LCA HDPE Dataset - ORIONT Ontology

Life Cycle Assessment (LCA) data for High-Density Polyethylene (HDPE) production, modeled using the ORIONT ontology.

## Contents

```
LCA_Oriont_Release/
├── mappings/
│   └── lca_r2rml_mapping.ttl      # R2RML mapping for OnTop/SQL databases
├── ontology/
│   ├── oriont.owl                 # ORIONT ontology (OWL/RDF-XML)
│   └── oriont_extension.ttl       # Extension with datatype properties
├── sql/
│   ├── lca_schema.sql             # MySQL schema definition
│   ├── HDPE_Beispieldatensatz.csv # HDPE flow data (162 rows)
│   └── Charakterisierungsfaktoren_ClimateChange2017.csv  # CF data (672 rows)
└── rdf/
    └── lca_knowledge_graph.nt     # Materialized RDF triples (N-Triples)
```

## Data Description

### HDPE Flow Data
- **Source**: HDPE production process data
- **Columns**: Activity, Flow, FlowType, FlowDirection, Kategorie, Measure, Unit
- **Flow Types**: ProductFlow, WasteFlow, ElementaryFlow
- **Records**: 162 flows

### Characterisation Factors
- **Source**: Climate Change 2017 (GWP100a)
- **Columns**: ElementaryFlow, EFCategories, CF, CFUnit
- **Unit**: kg CO2 eq/kg
- **Records**: 672 characterisation factors

## Ontology

The dataset uses the **ORIONT** ontology (ORIENTING LCSA Ontology) with custom extensions:

### Core Classes (oriont:)
- `Activity` - Production processes
- `Flow` (subtypes: `ProductFlow`, `WasteFlow`, `ElementaryFlow`)
- `FlowObject` - Physical materials/energy
- `CF` - Characterisation Factor
- `ImpactCategory`, `ImpactCategoryIndicator`

### Core Properties (oriont:)
- `isInputOf` - Links input flows to activities
- `isOutputOf` - Links output flows to activities
- `hasObjectType` - Links flows to flow objects
- `hasEFCategorisation` - Links flows/CFs to environmental compartments
- `hasReferenceFlow` - Links CF to flow objects
- `quantifiesImpactIndicator` - Links CF to impact indicators

### Extension Properties (oriont-ext:)
- `hasFlowName` - Flow name (xsd:string)
- `hasMeasureValue` - Quantitative value (xsd:decimal)
- `hasMeasureUnit` - Unit label (xsd:string)
- `hasCFValue` - CF numeric value (xsd:decimal)
- `hasCFUnitLabel` - CF unit label (xsd:string)

## Usage

### With OnTop (Virtual Knowledge Graph)

1. Import SQL schema into MySQL:
```sql
source sql/lca_schema.sql;
```

2. Load CSV data:
```sql
LOAD DATA LOCAL INFILE 'sql/HDPE_Beispieldatensatz.csv'
INTO TABLE hdpe_flows
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;
```

3. Configure OnTop with `mappings/lca_r2rml_mapping.ttl`

### Direct RDF Usage

Load `rdf/lca_knowledge_graph.nt` into any triplestore (Fuseki, GraphDB, etc.)

## Example SPARQL Queries (Competency Questions)

### CQ1: Input Flows of an Activity
```sparql
PREFIX oriont: <https://orienting.eu/oriont#>
PREFIX oriont-ext: <https://orienting.eu/oriont-ext#>

SELECT ?activity ?flowName ?measureValue ?measureUnit WHERE {
    ?flow oriont:isInputOf ?activity ;
          oriont-ext:hasFlowName ?flowName ;
          oriont-ext:hasMeasureValue ?measureValue ;
          oriont-ext:hasMeasureUnit ?measureUnit .
}
```

### CQ2: Output Flows of an Activity
```sparql
PREFIX oriont: <https://orienting.eu/oriont#>
PREFIX oriont-ext: <https://orienting.eu/oriont-ext#>

SELECT ?activity ?flowName ?measureValue ?measureUnit WHERE {
    ?flow oriont:isOutputOf ?activity ;
          oriont-ext:hasFlowName ?flowName ;
          oriont-ext:hasMeasureValue ?measureValue ;
          oriont-ext:hasMeasureUnit ?measureUnit .
}
```

### CQ3: Calculate Climate Change Impact (kg CO2 eq)
```sparql
PREFIX oriont: <https://orienting.eu/oriont#>
PREFIX oriont-ext: <https://orienting.eu/oriont-ext#>

SELECT ?activity (SUM(?flowValue * ?cfValue) AS ?totalClimateChangeImpact_kgCO2eq) WHERE {
    ?flow oriont:isOutputOf ?activity ;
          a oriont:ElementaryFlow ;
          oriont-ext:hasMeasureValue ?flowValue ;
          oriont:hasObjectType ?flowObject ;
          oriont:hasEFCategorisation ?efCat .
    ?cf oriont:hasReferenceFlow ?flowObject ;
        oriont:hasEFCategorisation ?efCat ;
        oriont-ext:hasCFValue ?cfValue ;
        oriont:quantifiesImpactIndicator ?indicator .
    ?indicator oriont:assessesImpactCategory ?impactCategory .
    ?impactCategory oriont:hasImpactCategoryName <https://orienting.eu/oriont#Climate%20change> .
}
GROUP BY ?activity
```

## License

[Add your license here]

## Citation

[Add citation information here]

## References

- ORIONT Ontology: https://orienting.eu/
- ORIENTING Project: https://cordis.europa.eu/project/id/958231
