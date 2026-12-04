// z2ui5_cci.cc.GeoCountries - the ISO 3166-1 alpha-2 code of a country and
// its name in the world atlas the geo charts draw (world-atlas, Natural Earth
// 1:110m).
//
// An app names a country by its code - DE, US - as WorldMap does and as a
// table of an SAP system holds it (T005-INTCA). The atlas names a country by
// its numeric code and its name, and three of its countries have no numeric
// code; the name is what every country has. So the table maps a code to that
// name, for the 175 countries of the atlas (Northern Cyprus and Somaliland
// have no code and are found by their name).
//
// Generated once from the names jsvectormap's world map carries for the same
// codes, and checked against the atlas by tools/chart-types.test.mjs.
sap.ui.define([], () => {
  "use strict";

  const NAMES = {
    AE: "United Arab Emirates", AF: "Afghanistan", AL: "Albania", AM: "Armenia",
    AO: "Angola", AQ: "Antarctica", AR: "Argentina", AT: "Austria", AU: "Australia",
    AZ: "Azerbaijan", BA: "Bosnia and Herz.", BD: "Bangladesh", BE: "Belgium",
    BF: "Burkina Faso", BG: "Bulgaria", BI: "Burundi", BJ: "Benin", BN: "Brunei",
    BO: "Bolivia", BR: "Brazil", BS: "Bahamas", BT: "Bhutan", BW: "Botswana",
    BY: "Belarus", BZ: "Belize", CA: "Canada", CD: "Dem. Rep. Congo",
    CF: "Central African Rep.", CG: "Congo", CH: "Switzerland", CI: "C\u00f4te d'Ivoire",
    CL: "Chile", CM: "Cameroon", CN: "China", CO: "Colombia", CR: "Costa Rica",
    CU: "Cuba", CY: "Cyprus", CZ: "Czechia", DE: "Germany", DJ: "Djibouti",
    DK: "Denmark", DO: "Dominican Rep.", DZ: "Algeria", EC: "Ecuador", EE: "Estonia",
    EG: "Egypt", EH: "W. Sahara", ER: "Eritrea", ES: "Spain", ET: "Ethiopia",
    FI: "Finland", FJ: "Fiji", FK: "Falkland Is.", FR: "France", GA: "Gabon",
    GB: "United Kingdom", GE: "Georgia", GH: "Ghana", GL: "Greenland", GM: "Gambia",
    GN: "Guinea", GQ: "Eq. Guinea", GR: "Greece", GT: "Guatemala", GW: "Guinea-Bissau",
    GY: "Guyana", HN: "Honduras", HR: "Croatia", HT: "Haiti", HU: "Hungary",
    ID: "Indonesia", IE: "Ireland", IL: "Israel", IN: "India", IQ: "Iraq", IR: "Iran",
    IS: "Iceland", IT: "Italy", JM: "Jamaica", JO: "Jordan", JP: "Japan", KE: "Kenya",
    KG: "Kyrgyzstan", KH: "Cambodia", KP: "North Korea", KR: "South Korea", KW: "Kuwait",
    KZ: "Kazakhstan", LA: "Laos", LB: "Lebanon", LK: "Sri Lanka", LR: "Liberia",
    LS: "Lesotho", LT: "Lithuania", LU: "Luxembourg", LV: "Latvia", LY: "Libya",
    MA: "Morocco", MD: "Moldova", ME: "Montenegro", MG: "Madagascar", MK: "Macedonia",
    ML: "Mali", MM: "Myanmar", MN: "Mongolia", MR: "Mauritania", MW: "Malawi",
    MX: "Mexico", MY: "Malaysia", MZ: "Mozambique", NA: "Namibia", NC: "New Caledonia",
    NE: "Niger", NG: "Nigeria", NI: "Nicaragua", NL: "Netherlands", NO: "Norway",
    NP: "Nepal", NZ: "New Zealand", OM: "Oman", PA: "Panama", PE: "Peru",
    PG: "Papua New Guinea", PH: "Philippines", PK: "Pakistan", PL: "Poland",
    PR: "Puerto Rico", PS: "Palestine", PT: "Portugal", PY: "Paraguay", QA: "Qatar",
    RO: "Romania", RS: "Serbia", RU: "Russia", RW: "Rwanda", SA: "Saudi Arabia",
    SB: "Solomon Is.", SD: "Sudan", SE: "Sweden", SI: "Slovenia", SK: "Slovakia",
    SL: "Sierra Leone", SN: "Senegal", SO: "Somalia", SR: "Suriname", SS: "S. Sudan",
    SV: "El Salvador", SY: "Syria", SZ: "eSwatini", TD: "Chad",
    TF: "Fr. S. Antarctic Lands", TG: "Togo", TH: "Thailand", TJ: "Tajikistan",
    TL: "Timor-Leste", TM: "Turkmenistan", TN: "Tunisia", TR: "Turkey",
    TT: "Trinidad and Tobago", TW: "Taiwan", TZ: "Tanzania", UA: "Ukraine", UG: "Uganda",
    US: "United States of America", UY: "Uruguay", UZ: "Uzbekistan", VE: "Venezuela",
    VN: "Vietnam", VU: "Vanuatu", XK: "Kosovo", YE: "Yemen", ZA: "South Africa",
    ZM: "Zambia", ZW: "Zimbabwe",
  };

  /**
   * The name of the country in the atlas, or undefined.
   *
   * @param {string} code an alpha-2 code, any case
   */
  const nameOf = (code) => NAMES[String(code || "").trim().toUpperCase()];

  return { NAMES, nameOf };
});
