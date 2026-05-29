//
//  ProperNoun.swift
//  SoundML
//
//  Created by 백현진 on 5/29/26.
//

import Foundation

/// Speech를 사용할 때 시스템 어휘에 포함되어 있지 않아도 인식되어야 하는 고유명사들의 모음입니다.
///
/// ex) 슬랙, 지라 등등
enum ProperNoun {
    static let contextualStrings: [String] = [
        "Slack",
        "Jira",
        "Confluence",
        "Notion",
        "GitHub",
        "GitLab",
        "GitKraken",
        "Bitbucket",
        "Figma",
        "Linear",
        "Asana",
        "Trello",
        "Monday",
        "Teams",
        "Zoom",
        "Google Drive",
        "Google Meet",
        "Dropbox",
        "OneDrive",
        "Salesforce",
        "Zendesk",
        "Datadog",
        "Sentry",
        "Firebase",
        "Firebase Analytics",
        "Supabase",
        "AWS",
        "Azure",
        "GCP",
        "Docker",
        "Kubernetes",
        "Fork",
        "Swift",
        "DB",
        "CoreData",
        "SwiftData",
        "Airtable",
        "Vercel",
        "Codex",
        "Claude Code",
        "Grok",
        "Open claw",
        "Hugging face",
        "VSCode",
        "IntelliJ",
        "pycharm",
        "Cursor",
        "Discord",
        "Django",
        "Ruby",
        "SourceTree",
        "Miro",
        "Kakaotalk",
    ]
}
