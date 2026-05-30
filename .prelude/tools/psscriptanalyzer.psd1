@{
    Severity     = @('Error', 'Warning')
    ExcludeRules = @(
        # Framework uses New-Variable -Scope Global intentionally for cross-module state sharing
        'PSAvoidGlobalVars',
        # Project targets PowerShell 7+ where UTF-8 without BOM is the default and correct encoding
        'PSUseBOMForUnicodeEncodedFile',
        # Collection-returning functions intentionally use plural nouns (e.g. Get-Prelude_FieldOptions)
        'PSUseSingularNouns',
        # Join-Path with positional parameters is universal PowerShell idiom; named form adds noise with no clarity gain
        'PSAvoidUsingPositionalParameters'
    )
}
