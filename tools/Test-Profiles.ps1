# PowerShell 7 includes Roslyn. Scan working files so uncommitted exports get checked before publishing.
# The XML reader allows local profile settings via entities, never remote DTD resolution.
# Keep exit, alias and retired API findings advisory until checked against their specific runtime.
param([string]$Repo=(Split-Path $PSScriptRoot),[string]$Output=(Join-Path ([IO.Path]::GetTempPath()) 'RebornProfiles-validation'))
$ErrorActionPreference='Stop'
$Repo=(Resolve-Path -LiteralPath $Repo).Path
[IO.Directory]::CreateDirectory($Output)|Out-Null
$files=Get-ChildItem -LiteralPath $Repo -File -Recurse | Where-Object Extension -in '.xml','.cs','.md','.json','.ps1','.txt','.csv'
$paths=@{}
foreach($file in $files){$paths[[IO.Path]::GetRelativePath($Repo,$file.FullName).Replace('\','/')]=$true}
# Snapshot from the compiled Farmer assembly, including non-prefixed child tags.
# The exporter refreshes this list without loading Farmer into the validator.
$blocked=[Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
foreach($name in (Get-Content "$PSScriptRoot/FarmerTags.txt")){[void]$blocked.Add($name)}
if(!$blocked.Contains('SoloDuty') -or !$blocked.Contains('Checkpoint')){throw 'Incomplete tag list'}
$issues=[Collections.Generic.List[object]]::new()
$links=[Collections.Generic.List[object]]::new()
$quests=[Collections.Generic.List[object]]::new()
$currents=[Collections.Generic.List[object]]::new()
function RecordIssue($kind,$line,$detail){$issues.Add([pscustomobject]@{File=$f;Line=$line;Check=$kind;Detail=$detail})}
function AttributeValue($node,$attr){foreach($a in $node.Attributes()){if($a.Name.LocalName -eq $attr){return $a.Value}};return ''}
function SyntaxErrors([string]$code){[Microsoft.CodeAnalysis.CSharp.CSharpSyntaxTree]::ParseText($code).GetDiagnostics()|Where-Object Severity -eq Error}
function ResolveLink($value,$line,$kind){
 if($value -match '^(?:\w+:|#|//)'){return}
 $value=[Uri]::UnescapeDataString(($value -split '#')[0])
 $absolute=[IO.Path]::GetFullPath([IO.Path]::Combine([IO.Path]::GetDirectoryName("$Repo/$f"),$value))
 $relative=[IO.Path]::GetRelativePath($Repo,$absolute).Replace('\','/')
 $exists=$paths.ContainsKey($relative) -or ($kind -eq 'Doc' -and (Test-Path -LiteralPath $absolute -PathType Container))
 $links.Add([pscustomobject]@{File=$f;Line=$line;Type=$kind;Target=$relative;Exists=$exists})
 if(!$exists){RecordIssue 'MissingTarget' $line $relative}
}
$settings=[Xml.XmlReaderSettings]::new()
$settings.DtdProcessing='Parse'
$settings.XmlResolver=$null
$settings.MaxCharactersFromEntities=1000000
$inventory=foreach($file in $files){
 $f=[IO.Path]::GetRelativePath($Repo,$file.FullName).Replace('\','/')
 $ext=[IO.Path]::GetExtension($f).TrimStart('.')
 $parts=$f.Split('/')
 $area=if($parts.Length -lt 2){'Root'}elseif($parts[0] -eq 'Questing Profiles'){if($parts[1] -eq 'MSQ' -and $parts[2] -in 'Endwalker','Dawntrail'){'Legacy MSQ'}elseif($parts[2] -eq 'Role Quests'){'Role Quests'}else{$parts[1]}}elseif($parts[0] -eq 'Relic Weapons'){$parts[1]}else{$parts[0]}
 $before=$issues.Count
 $reader=[IO.StreamReader]::new($file.OpenRead())
 $s=$reader.ReadToEnd()
 $reader.Dispose()
 $status='Listed';$order='';$chunks='';$tags='';$title=''
 if($f -eq 'repoinfo.json'){
   $meta=$s|ConvertFrom-Json
   if($meta.Branch -ne 'main' -or $meta.Url -ne 'https://github.com/DomesticWarlord/RebornProfiles.git'){RecordIssue 'Updater' 0 'Check main and canonical GitHub URL'}
 }
 if($ext -eq 'xml'){
   try{
    $xr=[Xml.XmlReader]::Create([IO.StringReader]::new($s),$settings)
    $doc=[Xml.Linq.XDocument]::Load($xr,[Xml.Linq.LoadOptions]::SetLineInfo)
    $xr.Dispose()
    $status='Parsed'
   }catch{$status='Invalid XML';RecordIssue 'XML' 0 $_.Exception.GetBaseException().Message}
   if($status -eq 'Parsed'){
    $root=$doc.Root
    foreach($element in $root.Descendants()){
      if($blocked.Contains($element.Name.LocalName) -or $element.Name.LocalName -match '^((LL|So)?SimpleDuty(Plus|Object)?|ExtendedDuty|EnterSoloDuty|PFWPF.*)$'){
        RecordIssue 'ManualStepRequired' ([Xml.IXmlLineInfo]$element).LineNumber $element.Name.LocalName
      }
    }
    if($s -match 'PandaFarmerWPF\.|DutyMechanic\.'){RecordIssue 'PluginReference' 0 $Matches[0]}
    if($f -match '^Questing Profiles/(MSQ/[2-7]\.x |Class Quests/|Aether Currents/)'){
      foreach($node in $root.Descendants()|Where-Object {$_.Name.LocalName -in 'LLJoinDuty','JoinDuty','LoadProfile','LLoadProfile','ALoadProfile','LeaveParty'}){
        RecordIssue 'StandaloneViolation' ([Xml.IXmlLineInfo]$node).LineNumber $node.Name.LocalName
      }
    }
    $title=$root.Element('Name').Value
    $orders=@($root.Elements('Order'))
    if($root.Name.LocalName -ne 'Profile' -or $orders.Count -ne 1 -or !$orders[0].HasElements){RecordIssue 'Structure' 1 "$($root.Name) / orders $($orders.Count)"}
    $order=$orders -join ' '
    $definitions=@{};$grinds=@{}
    foreach($chunk in $root.Descendants('CodeChunk')){
     $name=AttributeValue $chunk 'Name'
     $line=([Xml.IXmlLineInfo]$chunk).LineNumber
     if($definitions.ContainsKey($name)){RecordIssue 'DuplicateChunk' $line "$name (same text: $($definitions[$name] -ceq $chunk.Value.Trim()))"}
     $definitions[$name]=$chunk.Value.Trim()
     $chunks+=$chunk.Value
     if($name -ne $name.Trim() -or (AttributeValue $chunk 'Type') -ne (AttributeValue $chunk 'Type').Trim()){RecordIssue 'ChunkWhitespace' $line "Whitespace on name or type of $name"}
     $body=if((AttributeValue $chunk 'Type').Trim() -eq 'Definition'){"class Host { $($chunk.Value) }"}else{"class Host { async void Run() { $($chunk.Value) } }"}
     $err=@(SyntaxErrors $body)
     if($err.Count){RecordIssue 'ChunkSyntaxReview' $line "$name $($err[0].ToString())"}
    }
    foreach($g in $root.Descendants('GrindArea')){$grinds[(AttributeValue $g 'Name')]=$true}
    foreach($o in $orders){
     foreach($node in $o.Descendants()){
      $tag=$node.Name.LocalName
      $line=([Xml.IXmlLineInfo]$node).LineNumber; if($tag -in 'LoadPFWPFDungeon','PFWPFAutoParty','PFWPFMsqDuty'){RecordIssue 'PaidDependency' ([Xml.IXmlLineInfo]$node).LineNumber $tag}
      if($tag -notin 'RunCode','Hook','Grind','LoadProfile','LLoadProfile','ALoadProfile','PickupQuest','LLPickupQuest','SoPickUpQuest','PickupQuestPlus','TurnIn','LLTurnIn','SoTurnIn','If','While','GetTo','LoadPandaProfile','LLLeaveDuty','LeaveDuty'){continue}
      $line=([Xml.IXmlLineInfo]$node).LineNumber
      if($tag -in 'Hook','RunCode'){
        $named=AttributeValue $node 'Name'
        if($named -and !$definitions.ContainsKey($named)){$cat=if($definitions.Keys|Where-Object {$_.Trim() -eq $named.Trim()}){'ChunkSpacing'}else{'MissingChunk'};RecordIssue $cat $line "$tag $named"}
      }elseif($tag -eq 'Grind'){
        $ref=AttributeValue $node 'GrindRef'
        if($ref -and !$grinds.ContainsKey($ref)){$cat=if($grinds.Keys|Where-Object {$_.Trim() -eq $ref.Trim()}){'GrindSpacing'}else{'MissingGrind'};RecordIssue $cat $line $ref}
      }elseif($tag -in 'LoadProfile','ALoadProfile','LLoadProfile'){ResolveLink (AttributeValue $node 'Path') ([Xml.IXmlLineInfo]$node).LineNumber $tag}
      elseif($tag -eq 'LoadPandaProfile'){RecordIssue 'OldLoader' $line (AttributeValue $node 'ProfileName')}
      elseif($tag -in 'LLLeaveDuty','LeaveDuty'){
       if(!($node.Ancestors()|Where-Object {(AttributeValue $_ 'Condition') -match 'IsDutyEnded|IsDutyComplete'})){RecordIssue 'ExitReview' $line 'No recognized duty-end predicate on ancestor. Inspect earlier waits.'}
      }elseif($tag -eq 'GetTo'){
       if(!(AttributeValue $node 'ZoneId') -or !(AttributeValue $node 'XYZ')){RecordIssue 'TravelReview' $line $node.ToString().Split("`n")[0]}
      }elseif($tag -in 'If','While'){
        $condition=AttributeValue $node 'Condition'
        if(!$condition -or $condition -match '^ClassJobType\.\w+$' -or ($condition.Split('(').Count -ne $condition.Split(')').Count)){RecordIssue 'ConditionReview' $line $condition}
        if($condition -match '^not IsAetherCurrentCompleted\((\d+),\s*(\d+)\)'){
         $zone=$Matches[1];$idx=$Matches[2]
         $currents.Add([pscustomobject]@{File=$f;Line=$line;Zone=$zone;Index=$idx;Object=(($node.Descendants('UseObject')|ForEach-Object {AttributeValue $_ 'NpcId'}) -join ',')})
        }
      }else{
        $id=AttributeValue $node 'QuestId'
        if($id -and $tag -match 'TurnIn'){
           $guard=($node.Ancestors('If')|ForEach-Object {AttributeValue $_ 'Condition'}) -join '|'
           if($guard -match 'GetQuestStep\((\d+)\)' -and $Matches[1] -ne $id){RecordIssue 'TurnInReview' $line "Guard $($Matches[1]) vs TurnIn $id"}
        }
        if($id){$quests.Add([pscustomobject]@{File=$f;Line=$line;Quest=$id;Action=$tag;Npc=(AttributeValue $node 'NpcId');Guards=(($node.Ancestors('If')|ForEach-Object {AttributeValue $_ 'Condition'}) -join ' | ')})}
      }
     }
    }
   }
 }elseif($ext -eq 'cs'){
   $status='Syntax checked'
   $n=0;foreach($ln in $s.Split([char]10)){$n++;if($ln -match 'ScriptManager\.GetCondition\('){RecordIssue 'ApiReview' $n 'ScriptManager.GetCondition'} }
   foreach($e in (SyntaxErrors $s)){RecordIssue 'CSharp' ($e.Location.GetLineSpan().StartLinePosition.Line+1) $e.GetMessage()}
 }elseif($ext -eq 'md'){
   $status='Links scanned'
   $i=0;foreach($l in $s.Split("`n")){$i++;foreach($m in [regex]::Matches($l,'\]\(([^)]+)\)')){ResolveLink $m.Groups[1].Value $i 'Doc'}}
 }elseif($ext -eq 'json'){$status='JSON parsed';$null=$s|ConvertFrom-Json}
 $active=if($ext -eq 'xml'){$order+$chunks}else{$s}
 [pscustomobject]@{Area=$area;File=$f;Bytes=$file.Length;Status=$status;Name=$title;Alerts=$issues.Count-$before;FlyTo=([regex]::Matches($order,'(?i)<FlyTo\b')).Count;LisbethTravel=([regex]::Matches($order,'(?i)<LisbethTravel\b')).Count;Manual=([regex]::Matches($order,'(?i)<UserDialog\b')).Count;Stops=([regex]::Matches($active,'(?i)<(?:LL)?StopBot\b|TreeRoot\.Stop\(')).Count;MenuReview=([regex]::Matches($active,'(?i)Select(?:Icon)?String\.(?:ClickSlot|ClickLineEquals)|SelectStringOverride\s*=\s*"\d+')).Count;PandaDuty=([regex]::Matches($order,'(?i)<(?:LoadPFWPFDungeon|LoadPandaProfile|PFWPFAutoParty|PFWPFMsqDuty)\b')).Count;Lisbeth=$active -match 'Lisbeth';LegacyApi=$active -match 'ScriptManager\.GetCondition\(';SHA256=(Get-FileHash -LiteralPath $file.FullName).Hash}
}

$inventory|Export-Csv "$Output/Inventory.csv"
$links|Export-Csv "$Output/Links.csv"
$quests|Export-Csv "$Output/QuestActions.csv"
$currents|Export-Csv "$Output/Currents.csv"
$inventory|Group-Object Status|Select-Object Name,Count
$issues|Group-Object Check|Select-Object Name,Count



# A missing profile can otherwise disappear from the inventory and produce a false pass.
foreach($group in Import-Csv "$PSScriptRoot/StandaloneQuests.csv"|Group-Object File){
  $f=$group.Name
  if(!$paths.ContainsKey($f)){RecordIssue 'MissingProfile' 0 $f;continue}
  $xml=Get-Content -LiteralPath (Join-Path $Repo $f) -Raw
  foreach($entry in $group.Group){
    if($xml -notmatch ('(?i)\bQuestId="'+$entry.Quest+'"')){RecordIssue 'MissingQuest' 0 $entry.Quest}
  }
}
$slots=@{}
foreach($slot in $currents|Where-Object File -like 'Questing Profiles/Aether Currents/*'){
  $f=$slot.File
  $key="$($slot.Zone)/$($slot.Index)"
  if($slots.ContainsKey($key)){RecordIssue 'DuplicateCurrent' $slot.Line $key}
  $slots[$key]=$slot.Object
}
foreach($entry in Import-Csv "$PSScriptRoot/FieldCurrents.csv"){
  $f=$entry.File
  $key="$($entry.Zone)/$($entry.Index)"
  if($slots[$key] -ne $entry.PublicObject){RecordIssue 'FieldCurrent' 0 $key}
}
$issues|Export-Csv "$Output/Checks.csv"
$failures=@($issues|Where-Object Check -notin 'ExitReview','ApiReview','TravelReview')
if($failures.Count){$failures|Select-Object -First 12|Format-List;throw "$($failures.Count) validation errors"}
