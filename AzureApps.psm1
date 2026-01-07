###########################################################################################################
# Global
###########################################################################################################


$script:environments = @{
    '<tenant name 1>.onmicrosoft.com' = [pscustomobject]@{
        tenant = '<guid>'
    }
    '<tenant name 2>.onmicrosoft.com' = [pscustomobject]@{
        tenant = '<guid>'
    }
    '<tenant name 3>.onmicrosoft.com' = [pscustomobject]@{
        tenant = '<guid>'
    }
}

$script:sessions = @{}

$script:defaultSessionName = $null


function Get-AzureAppsEnvironments{
    [cmdletbinding()]
    param(
    )

    begin{
    }
    process{
        write-output ($script:environments.keys | sort)
    }
    end{
    }
}

function Connect-AzureAppsSession{
    [CmdletBinding()]
    param( 
        [parameter(position=0)]
        [argumentcompleter({
            param($commandName, $parameterName, $wordToComplete, $commandAst, $fakeBoundParameters)
            (Get-AzureAppsSessions).environmentname | where-object {$_ -ilike "$wordToComplete*"}
        })]
        [validatescript({
            if ($_ -notin (Get-AzureAppsSessions).environmentname){
                throw "'$_' not in set: $((Get-AzureAppsSessions).environmentname -join ", ")"
            }
            write-output $true
        })]
        [string]$SessionName = $script:defaultSessionName 
    )

    begin{
    }
    process{


        #this will update the websession
        $connection = Connect-AzAccount -Domain $script:sessions[$sessionname].environmentname

        if (-not $connection.context){
            remove-azureappssession $sessionname
            throw "Failed login"
        }

        $script:sessions[$sessionname].connection = $connection.context

    }
    end{
    }


}

function New-AzureAppsSession{
    [CmdletBinding()] 
    param( 
        [parameter(mandatory,position=0)]
        [argumentcompleter({
            param($commandName, $parameterName, $wordToComplete, $commandAst, $fakeBoundParameters)
            Get-AzureAppsEnvironments | where-object {$_ -ilike "$wordToComplete*"}
        })]
        [string]$Environment,

        [parameter(position=1)]
        [string] $Name
    )

    begin{
    }
    process{

        if (-not $name){
                $name = $environment
        }

        if ($script:sessions.containskey($name)){
            write-output 'Session name already in use'
            return
        }


        #this will update the websession
        $connection = Connect-AzAccount -Domain $environment

        if (-not $connection.context){
            remove-azureappssession $name
            throw "Failed login"
        }

        $script:sessions[$name] = [pscustomobject]@{
            environmentName = $environment
            environment = $script:environments[$environment]
            connection = $null
            context = $null
        }


        $script:sessions[$name].connection = $connection.context
        $script:sessions[$name].context = get-azcontext

        $script:defaultsessionname = $name
    }
    end{
    }


}

function Get-AzureAppsSessions{
    [CmdletBinding()] 
    param( 
    )

    foreach($session in $script:sessions.getenumerator()){
        [pscustomobject]@{
            EnvironmentName = $session.key
            Environment = $session.value.environment
            IsDefault = $session.key -eq $script:defaultsessionname
            Account = $session.value.Connection
            Context = $session.value.Context
        }
    }

}

function Set-AzureAppsDefaultSession{
    [CmdletBinding()]
    param( 
        [parameter(position=0)]
        [argumentcompleter({
            param($commandName, $parameterName, $wordToComplete, $commandAst, $fakeBoundParameters)
            (Get-AzureAppsSessions).environmentname | where-object {$_ -ilike "$wordToComplete*"}
        })]
        [validatescript({
            if ($_ -notin (Get-AzureAppsSessions).environmentname){
                throw "'$_' not in set: $((Get-AzureAppsSessions).environmentname -join ", ")"
            }
            write-output $true
        })]
        [string]$SessionName = $script:defaultSessionName 
    )

    begin{
    }

    process{
        if ($script:sessions.keys -notcontains $sessionname){
            write-output "session name does not exist"
            return
        }

        $script:defaultSessionName = $sessionname
    }

    end{
    }

}
function Get-AzureAppsDefaultSession{
    [CmdletBinding(SupportsShouldProcess=$true)]
    param()

    $script:defaultsessionname 
}


function Remove-AzureAppsSession{
    [CmdletBinding()]
    param( 
        [parameter(position=0)]
        [argumentcompleter({
            param($commandName, $parameterName, $wordToComplete, $commandAst, $fakeBoundParameters)
            (Get-AzureAppsSessions).environmentname | where-object {$_ -ilike "$wordToComplete*"}
        })]
        [validatescript({
            if ($_ -notin (Get-AzureAppsSessions).environmentname){
                throw "'$_' not in set: $((Get-AzureAppsSessions).environmentname -join ", ")"
            }
            write-output $true
        })]
        [string]$Name = $script:defaultSessionName 
    )

    begin{
    }

    process{

        if ($script:sessions.keys -notcontains $name){
            write-output "session name does not exist"
            return
        }

        $script:sessions.remove($name)
        
        if ($script:defaultSessionName -eq $name){
            $script:defaultSessionName = $null
        }
    }

    end{
    }

}

function Get-AzureAppsAppDetails{
    param(
        [parameter(mandatory, position=0)]
        [validateset('app-name-1','app-name-2','app-name-3')]
        [string]$App,

        [parameter(position=1)]
        [string]$Slot = $null,

        [parameter(position=2)]
        [argumentcompleter({
            param($commandName, $parameterName, $wordToComplete, $commandAst, $fakeBoundParameters)
            (Get-AzureAppsSessions).environmentname | where-object {$_ -ilike "$wordToComplete*"}
        })]
        [validatescript({
            if ($_ -notin (Get-AzureAppsSessions).environmentname){
                throw "'$_' not in set: $((Get-AzureAppsSessions).environmentname -join ", ")"
            }
            write-output $true
        })]
        [string]$SessionName = $script:defaultSessionName ,

        [parameter()]
        [switch]$AllEnvironmentVariables
    )

    $null = $script:sessions[$SessionName].connection | set-azcontext -confirm:$false

    if ($slot){
        $urlslot = "-$slot"
    }else{
        $urlslot = ""
    }

    $appdetails = @{
        'app-name-1' = @{

            url = "https://<app-name-1>$urlslot.scm.ancus-ase-ext01.appserviceenvironment.net/api/command"
            name = "<app-name-1>"
            exe =  "<exe name>"
            resourceGroup = '<Azure resource group name>'
        }
        'app-name-2' = @{
            url = "https://<app-name-2>$urlslot.scm.ancus-ase-ext01.appserviceenvironment.net/api/command"
            name = "<app-name-2>"
            exe =  "<exe name>"
            resourceGroup = '<Azure resource group name>'
        }
        'app-name-3' = @{
            url = "https://<app-name-3>$urlslot.scm.ancus-ase-ext01.appserviceenvironment.net/api/command"
            name = "<app-name-3>"
            exe =  "<exe name>"
            resourceGroup = '<Azure resource group name>'
        }
    }

    write-verbose ($appdetails[$app] | convertto-json -depth 10)

    #$environmentvariables = [System.Collections.Specialized.OrderedDictionary]::new()
    $appsettingshash = [System.Collections.Specialized.OrderedDictionary]::new()
    $appsettingsObjectshash = [System.Collections.Specialized.OrderedDictionary]::new()


    #if ($slot){

        if ($slot){
            $webapp = Get-AzWebAppSlot -ResourceGroupName $appdetails[$app].resourceGroup -name $appdetails[$app].name -slot $slot
            $profile = Get-AzWebAppSlotPublishingProfile -ResourceGroupName $appdetails[$app].resourceGroup -name $appdetails[$app].name -slot $slot
        }else{
            $webapp = Get-AzWebApp -ResourceGroupName $appdetails[$app].resourceGroup -name $appdetails[$app].name
            $profile = Get-AzWebAppPublishingProfile -ResourceGroupName $appdetails[$app].resourceGroup -name $appdetails[$app].name
        }

        if (-not $webapp){
            return
        }

        $environment = $webapp.SiteConfig.AppSettings | where name -eq ASPNETCORE_ENVIRONMENT | select -expand value
        $msdeployprofile = ([xml]$profile).publishdata.publishprofile | where publishmethod -eq msdeploy
        $profilecred = [pscredential]::new($msdeployprofile.username, ($msdeployprofile.userpwd | convertto-securestring -asplaintext))

    #    $setcommandresults = invoke-restmethod $appdetails[$app].url -Authentication Basic -cred ($profilecred) -Method post -body (@{command="set"}|convertto-json) -ContentType 'application/json'
    #
    #    $multiline = $false
    #    foreach($line in $setCommandResults.output |split){
    #
    #        if ($line.trim().length -eq 0){
    #            continue
    #        }
    #        if ($line -match 'begin rsa private key'){
    #            $multiline=$true
    #        }
    #
    #        if (-not $multiline){
    #            $split = $line.split('=',2)
    #            if ($split.count -lt 1){
    #                continue
    #            }
    #            $key = $split[0]
    #            $value = $split[1]
    #        }else{
    #            if ($line -match 'begin rsa private key'){
    #                $split = $line.split('=',2)
    #                if ($split.count -lt 1){
    #                    continue
    #                }
    #
    #                $key = $split[0]
    #                $value = $split[1]
    #            }else{
    #                $value += "`n$line"
    #            }
    #            if ($line -match 'end rsa private key'){
    #                $multiline=$false
    #            }
    #        }
    #
    #        if (-not $multiline){
    #            if ($allenvironmentvariables -or $key -match '^APPSETTING_'){
    #                $environmentvariables.add($key, $value)
    #            }
    #        }
    #
    #    }

    #    $appsettings = invoke-restmethod $appdetails[$app].url -Authentication Basic -cred ($profilecred) -Method post -body (@{command="powershell -command get-content d:\home\site\wwwroot\appsettings.$environment.json"}|convertto-json) -ContentType 'application/json'| select -expand output | convertfrom-json 
        $webapp.siteconfig.appsettings | sort name | % {$appsettingshash.add($_.name,$_.value)}
        $appsettings = [pscustomobject]$appsettingshash

        function go {
            param(
                $parent,
                $level,
                $fields,
                $endValue
            )


            [int]$intTest = 0
            $isArrayField = [int]::TryParse($fields[$level],[ref]$inttest)
            

            if ($level -ge $fields.length - 1){

                if ($parent -is [System.Collections.Specialized.OrderedDictionary]){
                    $parent.add($fields[$level], $endValue)
                }else{
                    $parent = $endvalue
                }


            }else{

                $childIsArrayField = [int]::TryParse($fields[$level + 1],[ref]$inttest)


                if (-not $parent.contains($fields[$level])){
                    if ($childisarrayfield){
                        $parent.add($fields[$level], @())
                    }else{
                        $parent.add($fields[$level], [System.Collections.Specialized.OrderedDictionary]::new())
                    }
                }

                if ($childisarrayfield){
                    $newlevel = $level + 2
                    $arr = $parent[$fields[$level]] ?? @()

                    if ($arr.length -eq $inttest){
                        if ($newlevel -ge $fields.length){
                            $parent[$fields[$level]] += $null
                        }else{
                            $parent[$fields[$level]] += [System.Collections.Specialized.OrderedDictionary]::new()
                        }
                    }
                    $parent[$fields[$level]][$inttest] = go $parent[$fields[$level]][$inttest] ($level + 2) $fields $endvalue
                }else{
                    $parent[$fields[$level]] = go $parent[$fields[$level]] ($level + 1) $fields $endvalue
                }
            }

            $parent
        }

        foreach($settingsKey in ($appsettingshash.keys | sort)){

            $fields = $settingskey -split '__'

            $appsettingsobjectshash = go $appsettingsobjectshash 0 $fields $appsettingshash[$settingskey]

            
        }

        $files = invoke-restmethod $appdetails[$app].url -Authentication Basic -cred ($profilecred) -Method post -body (@{command='powershell -command "get-childitem d:\home\site\wwwroot\ -r | select creationtime,lastwritetime,directoryname,name,psiscontainer|convertto-json"'}|convertto-json) -ContentType 'application/json'| select -expand output | convertfrom-json
        $environmentVars = invoke-restmethod $appdetails[$app].url -Authentication Basic -cred ($profilecred) -Method post -body (@{command='powershell -command "get-childitem env: | select key,value |convertto-json"'}|convertto-json) -ContentType 'application/json'| select -expand output | convertfrom-json

    $files | % {
        $_.lastwritetime = $_.lastwritetime.tolocaltime()
        $_.creationtime = $_.creationtime.tolocaltime()
    }

    [pscustomobject]@{
        Name = $app
        Slot = $slot
        DeployProfile = $msdeployprofile
        AppSettings = $appsettingsobjectshash.tojson().fromjson()
        EnvironmentVars = $environmentVars
    #    EnvironmentVariables = [pscustomobject]$environmentvariables
    #    AppsettingsFile = $appsettings
        Files = $files | sort directoryname, name | select creationtime,lastwritetime,directoryname,@{name='Name';ex={$_.psiscontainer ? "$($PSStyle.FileInfo.Directory)$($_.name)$($PSStyle.reset)" : $_.name}}
#        DeploymentToAzureAt = $files | where name -eq $appdetails[$app].exe | select -expand lastwritetime
        LastModified = $webapp.LastModifiedTimeUtc.ToLocalTime()
        WebApp = $webapp
    }
}



Export-ModuleMember -Function  *-*

