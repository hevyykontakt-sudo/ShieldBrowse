import Foundation

enum ContentBlockerRules {
    static let ruleIdentifier = "com.shieldbrowse.trackerblocker.v1"

    static let jsonRules: String = """
    [
      {
        "trigger": { "url-filter": ".*doubleclick\\\\.net.*", "load-type": ["third-party"] },
        "action": { "type": "block" }
      },
      {
        "trigger": { "url-filter": ".*googlesyndication\\\\.com.*", "load-type": ["third-party"] },
        "action": { "type": "block" }
      },
      {
        "trigger": { "url-filter": ".*googleadservices\\\\.com.*", "load-type": ["third-party"] },
        "action": { "type": "block" }
      },
      {
        "trigger": { "url-filter": ".*google-analytics\\\\.com.*", "load-type": ["third-party"] },
        "action": { "type": "block" }
      },
      {
        "trigger": { "url-filter": ".*googletagmanager\\\\.com.*", "load-type": ["third-party"] },
        "action": { "type": "block" }
      },
      {
        "trigger": { "url-filter": ".*adservice\\\\.google\\\\..*", "load-type": ["third-party"] },
        "action": { "type": "block" }
      },
      {
        "trigger": { "url-filter": ".*taboola\\\\.com.*", "load-type": ["third-party"] },
        "action": { "type": "block" }
      },
      {
        "trigger": { "url-filter": ".*outbrain\\\\.com.*", "load-type": ["third-party"] },
        "action": { "type": "block" }
      },
      {
        "trigger": { "url-filter": ".*criteo\\\\.(com|net).*", "load-type": ["third-party"] },
        "action": { "type": "block" }
      },
      {
        "trigger": { "url-filter": ".*scorecardresearch\\\\.com.*", "load-type": ["third-party"] },
        "action": { "type": "block" }
      },
      {
        "trigger": { "url-filter": ".*amazon-adsystem\\\\.com.*", "load-type": ["third-party"] },
        "action": { "type": "block" }
      },
      {
        "trigger": { "url-filter": ".*adnxs\\\\.com.*", "load-type": ["third-party"] },
        "action": { "type": "block" }
      },
      {
        "trigger": { "url-filter": ".*pubmatic\\\\.com.*", "load-type": ["third-party"] },
        "action": { "type": "block" }
      },
      {
        "trigger": { "url-filter": ".*rubiconproject\\\\.com.*", "load-type": ["third-party"] },
        "action": { "type": "block" }
      },
      {
        "trigger": { "url-filter": ".*hotjar\\\\.com.*", "load-type": ["third-party"] },
        "action": { "type": "block" }
      },
      {
        "trigger": { "url-filter": ".*connect\\\\.facebook\\\\.net.*fbevents.*", "load-type": ["third-party"] },
        "action": { "type": "block" }
      }
    ]
    """
}
