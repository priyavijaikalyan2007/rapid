// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 84c4d621-883c-4bf7-8779-f774c1c48979
// COMPONENT: Native opening metadata contracts
// PURPOSE: Verify OS-visible URL and Finder actions without changing this machine's defaults.
import test from 'node:test';
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

function metadata(platform)
{
    const path = fileURLToPath(new URL(`../../apple/${platform}/Info.plist`, import.meta.url));
    return JSON.parse(execFileSync('/usr/bin/plutil', ['-convert', 'json', '-o', '-', path], { encoding: 'utf8' }));
}

test('both native platforms register the explicit Monoleaf opening scheme', { skip: process.platform !== 'darwin' }, () => {
    for (const platform of ['Mac', 'Mobile'])
    {
        assert.ok(metadata(platform).CFBundleURLTypes?.some(type => type.CFBundleURLSchemes.includes('monoleaf')));
    }
});

test('Finder receives a native file/folder service without becoming the folder default', { skip: process.platform !== 'darwin' }, () => {
    const value = metadata('Mac');
    const service = value.NSServices?.find(item => item.NSMessage === 'openInMonoleaf');
    assert.ok(service);
    assert.ok(service.NSSendTypes.includes('public.file-url'));
    assert.equal(service.NSMenuItem.default, 'Open in Monoleaf');
    const folder = value.CFBundleDocumentTypes.find(type => type.LSItemContentTypes.includes('public.folder'));
    assert.equal(folder?.LSHandlerRank, 'Alternate');
    assert.ok(value.UTImportedTypeDeclarations[0].UTTypeTagSpecification['public.filename-extension'].includes('mdown'));
});
