# khtools (development version)

## Ny eller endret funksjonalitet
- `duckdb_merge_tables` har fått et .silent-argument, for å kunne la være å vise sammendraget om det ikke ønskes.
- `pq_read` (med `read_pq`-alias) har fått et cols-argument, for å kunne lese bare noen kolonner
- ny funksjon `pq_info` leser metadata for en parquet-fil og returnerer en liste med relevant informasjon 
- ny funksjon `sql_quote_L` som wrapper rundt DBI::dbquoteLiteral

## Andre endringer
- Oppdatert tester og dokumentasjon
- 

# khtools 1.1.0 (2026-12-08)

## Ikke-bakoverkompatible endringer

- Innført ny konfigurasjonsarkitektur som skiller felles KH-arkitektur fra pakkespesifikk konfigurasjon.
- KH-spesifikke options flyttes fra khtools.* til felles kh.*-options.
- connect_access() tar nå en komplett filsti i stedet for navnet på en R-option.
- Pakker som benytter den tidligere konfigurasjonsstrukturen, må tilpasses den nye arkitekturen.

## Ny konfigurasjonsarkitektur

- Felles KH-arkitektur skilles fra pakkespesifikk konfigurasjon og lastes som kh.*-options.
- Filstier defineres sentralt og gjøres tilgjengelige som komplette filstier, for eksempel kh.paths$filgruppe$ny og kh.paths$database$khelsa.
- Pakkene kan hente listen over egne konfigurasjonsfiler fra den felles arkitekturen. 
- Felles standardverdier kan fortsatt hentes fra config-globals.yml.
- Eksisterende pakkespesifikke verdier beholdes under migreringen.
- Senere konfigurasjonsfiler kan overstyre verdier fra tidligere filer.
- Pakkespesifikke konfigurasjonsfiler er valgfrie. Nye KH-pakker kan derfor benytte kun den felles arkitekturen dersom de ikke trenger egne options.
- Options som skal kunne variere mellom pakkene, beholder pakke-prefiks. Felles arkitektur skal ikke dupliseres mellom pakkene.
- Nye funksjoner for innlasting og håndtering av konfigurasjon: 
- config_get_options()
- config_load_package_options()

## Validering og dynamiske options

- Lagt til config_package_options_are_default() for å sammenligne aktive pakkeoptions med ferske standardverdier fra GitHub.
- Dynamiske options kan inngå i samme validering.
- TAB-dimensjoner leses dynamisk fra KHELSA og eksponeres som kh.dim.tab, slik at nye dimensjoner i Access oppdages uten manuell oppdatering av konfigurasjonen.
- Lagt til config_check_package_update() for å kontrollere om en nyere pakkeversjon er tilgjengelig på GitHub.

## Endringer i DuckDB-håndtering

- Endret håndtering av midlertidige DuckDB-filer: 
- Hver database benytter nå sin egen midlertidige mappe.
- Tidligere felles temp-mappe benyttes ikke lenger.
- Dette reduserer risikoen for konflikter mellom ulike arbeidsdatabaser.
- Deaktivert Roaring-komprimering ved opprettelse og tilkobling til DuckDB-databaser som en midlertidig løsning på korrupsjonsproblemer i DuckDB på Windows.

## khtools som generell hjelpepakke

- khtools initialiserer nå bare egne standardverdier fra config-khtools.yml.
- connect_access() er frikoblet fra KH-spesifikke databaseoptions.
- KH-spesifikk filstruktur, databaseplassering og dimensjonsinformasjon er flyttet ut av khtools.*.
- Endringene viderefører arbeidet med å gjøre khtools anvendelig også utenfor KH-produksjonsapparatet.

## Andre endringer

- Oppdatert og utvidet testene for den nye konfigurasjonsarkitekturen.
- Tilpasset DuckDB-testene til den nye håndteringen av midlertidige filer.


# khtools 1.0.0 (2026-11-25)

Første stabile versjon av `khtools`.

`khtools` samler generell funksjonalitet som brukes på tvers av KH-produksjonsapparatet, blant annet databasehåndtering, DuckDB-operasjoner, konfigurasjon, SQL-hjelpefunksjoner, filkonvertering og konsollmeldinger.

## DuckDB

### Oppretting og tilkobling

* `duckdb_init()` oppretter en tom lokal arbeidsdatabase med konfigurerbar grense for minnebruk og separat område for midlertidige filer.
* `duckdb_init()` kan brukes både innenfor og utenfor KH-produksjonsapparatet. Databasenavn, lagringsområde og minnegrense kan angis eksplisitt.
* Standard lagringsområde og minnegrense kan konfigureres per maskin gjennom `khtools.duckdbopts`.
* Lagt til `duckdb_connect()` for å koble til en eksisterende arbeidsdatabase uten å slette eksisterende tabeller.
* Lagt til `duckdb_disconnect()` for å lukke en databaseforbindelse uten å slette databasefilen.
* `duckdb_shutdown()` lukker forbindelsen og sletter arbeidsdatabasen, WAL-filen og tilhørende tempområde.
* `duckdb_clean()` kjører `CHECKPOINT` og `VACUUM` for å rydde databasen etter større operasjoner.
* DuckDB-funksjonaliteten krever `duckdb >= 1.5.5`.

### Inspeksjon og lesing

* `duckdb_table_exists()` sjekker om en tabell finnes.
* `duckdb_get_tables()` returnerer tabellene i databasen.
* `duckdb_get_columns()` returnerer kolonnenavn for en tabell.
* `duckdb_get_column_types()` returnerer DuckDB-datatypene for kolonnene i en tabell.
* `duckdb_fetch_table()` leser en DuckDB-tabell til `data.table`, med mulighet for å begrense antall rader.

### Oppretting og skriving av tabeller

* `duckdb_write_table()` skriver `data.frame`/`data.table` til DuckDB og støtter både permanente og midlertidige tabeller.
* `duckdb_create_new_table()` oppretter en ny tabell fra et SQL-uttrykk og stopper dersom måltabellen allerede finnes.
* `duckdb_drop_tables()` sletter én eller flere tabeller dersom de finnes.
* `duckdb_ensure_columns()` sikrer at angitte kolonner finnes og oppretter manglende kolonner med spesifisert DuckDB-type.

### Oppdatering og kombinasjon av tabeller

* `duckdb_replace_table()` erstatter en eksisterende tabell atomisk med en annen tabell.
* `duckdb_replace_existing_table()` erstatter innholdet i en eksisterende tabell med resultatet av et SQL-uttrykk via en midlertidig tabell. Dette gjør det mulig å transformere en tabell uten å lese fra og skrive direkte til samme tabell.
* `duckdb_write_and_replace_table_from_R()` skriver et R-datasett til en midlertidig tabell og erstatter deretter måltabellen.
* `duckdb_merge_tables()` legger nye kolonner fra én DuckDB-tabell til en annen basert på eksplisitt angitte join-kolonner.
* `duckdb_append_table()` legger rader fra én DuckDB-tabell til en annen etter kolonnenavn. Manglende kolonner opprettes automatisk med riktig datatype, tilsvarende prinsippet i `data.table::rbindlist(use.names = TRUE, fill = TRUE)`.

### Eksport fra DuckDB

* `duckdb_save_file()` eksporterer tabeller eller SQL-resultater direkte fra DuckDB.
* Parquet eksporteres med ZSTD-komprimering.
* CSV eksporteres med header og semikolon som skilletegn.

## Parquet og filkonvertering

* Lagt til `read_pq()` som en enkel wrapper rundt `arrow::read_parquet()` og returnerer resultatet som `data.table`.
* Lagt til `convert_spss_to_parquet()` for å lese SPSS-filer og lagre dem som Parquet.
* Parquet-støtten gir en felles inngang for effektiv lagring og innlesing av større datasett.

## SQL-hjelpefunksjoner

* `sql_quote_I()` gir en enkel wrapper rundt `DBI::dbQuoteIdentifier()` for sikker quoting av tabell- og kolonnenavn.
* `sql_quote_S()` gir en enkel wrapper rundt `DBI::dbQuoteString()` for sikker quoting av tekstverdier og filstier i SQL.
* DuckDB-funksjonene bruker quoting av dynamiske tabellnavn, kolonnenavn og strenger der dette er nødvendig.

## Konfigurasjon og options

* `khtools` leser global og pakkespesifikk konfigurasjon fra YAML-filer.
* Globale verdier kombineres med pakkespesifikk konfigurasjon, der pakkespesifikke verdier overstyrer globale defaults.
* Konfigurasjonen eksponeres som pakkespesifikke R-options, eksempelvis `khtools.*` og `khfunctions.*`.
* `khtools` setter ved lasting en dynamisk liste over gyldige dimensjonsnavn basert på aktive `TAB1`, `TAB2` og `TAB3` i KHelsa-databasen.
* Det finnes intern støtte for å kontrollere om aktive options fortsatt samsvarer med konfigurasjonsfilene.
* Det finnes intern støtte for å kontrollere om en nyere pakkeversjon er tilgjengelig på GitHub.

## Databasetilkobling

* Felles logikk for tilkobling til Microsoft Access-databaser er samlet i `khtools`.
* Interne tilkoblingsfunksjoner brukes for blant annet KHelsa- og geokodedatabasene.
* Databasestier styres gjennom options fremfor å hardkodes i funksjonene.

## Logging

* `msg()` skriver meldinger til konsollen og flusher output slik at framdriftsmeldinger vises fortløpende.
* `header()` gir standardiserte overskrifter i konsolloutput.
* Konsolloutput kan deaktiveres gjennom `khtools.silent`, blant annet for testing.

## Kvalitet og testing

* Etablert automatiske tester for sentral database-, DuckDB-, konfigurasjons- og hjelpefunksjonalitet.
* DuckDB-testene kjøres mot isolerte midlertidige arbeidsdatabaser.
* `duckdb_init()` er testet for å alltid starte med en tom arbeidsdatabase.
* `duckdb_connect()` og `duckdb_disconnect()` er testet for å bevare eksisterende database og tabeller mellom funksjonskall.
* Eksplisitte innstillinger for lagringsområde og minnegrense kan overstyre konfigurerte defaults.
* Pakken passerer `R CMD check` uten errors, warnings eller notes.
