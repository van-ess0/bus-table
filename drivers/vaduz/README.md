# Vaduz

- Source: the community-run Swiss public transport API,
  <https://transport.opendata.ch/docs.html>. No key is needed. It has no fixed
  limit per client, but throttles applications that repeat the same question
  every few seconds.
- Data: opentransportdata.swiss, <https://opentransportdata.swiss/en/terms-of-use/>,
  which asks to be named as the source.
- Liechtenstein's buses are part of the Swiss national timetable.
- The search covers every stop of the Swiss timetable, not only Vaduz.
- Protocol version 1 has no mode for funiculars and cableways; they are shown
  as trains.
- Verified against the live service in December 2026.
