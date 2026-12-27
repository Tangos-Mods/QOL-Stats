# Applies the built patch to assets.xml the way the mod loader does (add, append, remove, Content, ModValue) and writes the two lists.
# The loader inside the game (3.0.2) inserts only the first match of a ModValue and what follows it in the same place; newer ones insert every match.
# Before that, unless told to leave the game as it is, it plays the other mod: a new house, a new good, a new workshop that burns coal, a new need in a vanilla house and things derived from others.
param($assets, $patch, $out, [switch]$newer, [switch]$plain)
[Diagnostics.Process]::GetCurrentProcess().PriorityClass = 'BelowNormal'
$doc = New-Object Xml.XmlDocument; $doc.Load($assets)
$ops = New-Object Xml.XmlDocument; $ops.Load($patch)
$other = New-Object Xml.XmlDocument
$other.LoadXml(@"
<X><Asset><Template>ResidenceBuilding7</Template><Values><Standard><GUID>1500000100</GUID></Standard><Residence7><PopulationLevel>1500000200</PopulationLevel><NeedsList>
<Item><Need>1500000001</Need><NeedConsumptionRate>0.0125</NeedConsumptionRate></Item><Item><Need>1500000002</Need></Item>
<Item><Need>1500000003</Need><NeedConsumptionRate>0.02</NeedConsumptionRate><IsOnlyAvailableThroughBuff>1</IsOnlyAvailableThroughBuff></Item></NeedsList></Residence7></Values></Asset>
<Asset><Template>ResidenceBuilding7</Template><Values><Standard><GUID>1500000101</GUID></Standard><Residence7><PopulationLevel>1500000200</PopulationLevel><NeedsList>
<Item><VectorElement><InheritedIndex>0</InheritedIndex></VectorElement><NeedConsumptionRate>0.5</NeedConsumptionRate></Item><Item><Need>1500000001</Need><NeedConsumptionRate>0.01</NeedConsumptionRate></Item></NeedsList></Residence7></Values></Asset>
<Asset><Template>Product</Template><Values><Standard><GUID>1500000300</GUID></Standard><Product><StorageLevel>Building</StorageLevel></Product></Values></Asset>
<Asset><Template>Production</Template><Values><Standard><GUID>1500000400</GUID></Standard><FactoryBase><NeedsFuelInput>1</NeedsFuelInput></FactoryBase></Values></Asset>
<Asset><Template>OwnTemplate</Template><Values><Standard><GUID>1500000301</GUID></Standard><Product><StorageLevel>Building</StorageLevel></Product></Values></Asset>
<Asset><BaseAssetGUID>1500000100</BaseAssetGUID><Values><Standard><GUID>1500000102</GUID></Standard></Values></Asset>
<Asset><BaseAssetGUID>3087</BaseAssetGUID><Values><Standard><GUID>1500000103</GUID></Standard><Residence7><PopulationLevel>1500000200</PopulationLevel></Residence7></Values></Asset>
<Asset><BaseAssetGUID>1500000100</BaseAssetGUID><Values><Standard><GUID>1500000104</GUID></Standard><Residence7><NeedsList><Item><Need>1500000002</Need></Item></NeedsList></Residence7></Values></Asset>
<Asset><BaseAssetGUID>1500000300</BaseAssetGUID><Values><Standard><GUID>1500000302</GUID></Standard><Product><BasePrice>5</BasePrice></Product></Values></Asset>
<Asset><BaseAssetGUID>1500000300</BaseAssetGUID><Values><Standard><GUID>1500000303</GUID></Standard><Product><IsAbstract>1</IsAbstract></Product></Values></Asset>
<Asset><BaseAssetGUID>1500000300</BaseAssetGUID><Values><Standard><GUID>1500000304</GUID></Standard><Product><StorageLevel>Area</StorageLevel></Product></Values></Asset>
<Asset><BaseAssetGUID>1500000400</BaseAssetGUID><Values><Standard><GUID>1500000401</GUID></Standard><FactoryBase><CycleTime>30</CycleTime></FactoryBase></Values></Asset>
<Asset><BaseAssetGUID>1500000400</BaseAssetGUID><Values><Standard><GUID>1500000402</GUID></Standard><FactoryBase><NeedsFuelInput>0</NeedsFuelInput></FactoryBase></Values></Asset></X>
"@)
$last = $doc.SelectSingleNode("//Asset[Values/Standard/GUID='3087']")
if (-not $plain) { foreach ($a in $other.DocumentElement.ChildNodes) { [void]$last.ParentNode.AppendChild($doc.ImportNode($a, $true)) }
$need = $doc.CreateElement('Item'); $need.InnerXml = '<Need>1500000001</Need><NeedConsumptionRate>0.0043745</NeedConsumptionRate>'
[void]$last.SelectSingleNode('Values/Residence7/NeedsList').AppendChild($need) }

function Set-Values($node) {
    foreach ($mv in @($node.SelectNodes('descendant-or-self::ModValue'))) {
        $parent = $mv.ParentNode; $path = $mv.GetAttribute('Insert'); $r = $parent.CreateNavigator().Evaluate($path)
        if ($r -is [Xml.XPath.XPathNodeIterator]) {
            $found = @($parent.SelectNodes($path))
            if (-not $newer) { $x = $found[0]; $found = @(while ($x) { $x; $x = $x.NextSibling }) }
            foreach ($x in $found) { [void]$parent.InsertBefore($x.CloneNode($true), $mv) }
        }
        else { [void]$parent.InsertBefore($doc.CreateTextNode(([double]$r).ToString('R', [Globalization.CultureInfo]::InvariantCulture)), $mv) }
        [void]$parent.RemoveChild($mv)
    }
}
foreach ($op in $ops.SelectNodes('/ModOps/ModOp')) {
    $kind = 'Add', 'Append', 'Remove' | Where-Object { $op.HasAttribute($_) }
    if ($kind) { $path = $op.GetAttribute($kind) } else { $kind = 'Append'; $path = "//Asset[Values/Standard/GUID='$($op.GetAttribute('GUID'))']" }
    $targets = @($doc.SelectNodes($path))
    "$($targets.Count) $path"
    $content = if ($op.HasAttribute('Content')) { @($doc.SelectNodes($op.GetAttribute('Content'))) } else { @($op.SelectNodes('*')) }
    foreach ($t in $targets) {
        if ($kind -eq 'Remove') { [void]$t.ParentNode.RemoveChild($t); continue }
        $after = $t
        foreach ($c in $content) {
            $new = $doc.ImportNode($c, $true)
            if ($kind -eq 'Add') { [void]$t.AppendChild($new) } else { [void]$t.ParentNode.InsertAfter($new, $after); $after = $new }
            Set-Values $new
        }
    }
}
"$($doc.SelectNodes('//QolRow|//QolRowBase|//QolRowLevel|//ModValue').Count) left over"
$x = '<X>'; foreach ($g in 1980117010, 1980117011, 1980117012) { $x += $doc.SelectSingleNode("//Values[Standard/GUID='$g']").OuterXml }
[IO.File]::WriteAllText($out, $x + '</X>')
