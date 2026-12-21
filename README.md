# sitemap

Use this package when you want to write or read a sitemap under the Sitemaps protocol 0.9 published at sitemaps.org.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/sitemap", branch: "main")`
- `.product(name: "Sitemap", package: "sitemap")`
- `.product(name: "Sitemap Language Alternates", package: "sitemap")`
- `.product(name: "Sitemap Fetch", package: "sitemap")`

## Products

- `Sitemap` (library)
- `Sitemap Language Alternates` (library)
- `Sitemap Fetch` (library)

## Traits

- `BCP47`
- `Fetch`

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

### Sitemap_Fetch

- `Sitemap.Fetch` (struct)
- `Sitemap.Fetch.Error` (enum)
- `Sitemap.Fetch.Error.Reason` (enum)

### Sitemap_Language_Alternates

- `Sitemap.Alternate` (struct)
- `Sitemap.Alternate.Error` (enum)
- `Sitemap.Alternate.Language` (enum)
