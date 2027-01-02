# sitemap

Use this package when you want to write or read a sitemap under the Sitemaps protocol 0.9 published at sitemaps.org.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Only this package's own tests cover it: no public test program and no public test data does.

## Install

- `.package(url: "https://github.com/rule-codes/sitemap", branch: "main")`
- `.product(name: "Sitemap", package: "sitemap")`
- `.product(name: "Sitemap Language Alternates", package: "sitemap")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Sitemap` (library)
- `Sitemap Language Alternates` (library)

## Traits

- `BCP47`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Sitemap

- `Sitemap` (enum)
- `Sitemap.Builder` (enum)
- `Sitemap.Datetime` (enum)
- `Sitemap.Datetime.Error` (enum)
- `Sitemap.Extension` (struct)
- `Sitemap.Extension.Error` (enum)
- `Sitemap.Frequency` (enum)
- `Sitemap.Index` (struct)
- `Sitemap.Index.Entry` (struct)
- `Sitemap.Limit` (enum)
- `Sitemap.Limit.Error` (enum)
- `Sitemap.Location` (struct)
- `Sitemap.Location.Error` (enum)
- `Sitemap.Parse` (enum)
- `Sitemap.Parse.Error` (enum)
- `Sitemap.Priority` (struct)
- `Sitemap.Priority.Error` (enum)
- `Sitemap.URL` (struct)
- `Sitemap.URLSet` (struct)

### Sitemap_Language_Alternates

- `Sitemap.Alternate` (struct)
- `Sitemap.Alternate.Error` (enum)
- `Sitemap.Alternate.Language` (enum)
