# Helsinki region (HSL, through Digitransit)

**Not verified against the live service**: the API needs a personal key. The
driver and its fixtures follow the official documentation and the OpenTripPlanner
GraphQL schema.

## Getting a key

Register at https://portal-api.digitransit.fi, subscribe to the Digitransit API
product and enter the subscription key in the app. Registration is described at
https://digitransit.fi/en/developers/api-registration/.

## Terms

https://digitransit.fi/en/developers/apis/7-terms-of-use/: data is licensed
under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Users must name
Digitransit as the author and say when the data was received (the example given
there is "(c) Digitransit 2021"). The app shows the attribution, followed on the
timetable by the time of the last update.

## Notes

- Documentation: https://digitransit.fi/en/developers/apis/1-routing-api/
- Schema: https://github.com/opentripplanner/OpenTripPlanner/blob/dev-2.x/application/src/main/resources/org/opentripplanner/apis/gtfs/schema.graphqls
- Every platform is a stop of its own; the search result shows its code.
