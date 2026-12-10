---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/Send-FogImage
schema: 2.0.0
---

# Send-FogImage

## SYNOPSIS
Start or schedule a deploy task for a fog host

## SYNTAX

### byId
```
Send-FogImage [-hostId <Object>] [-StartAtTime <DateTime>] [-imageName <String>] [-debugMode] [-NoWol]
 [-shutdown] [-NoSnapins] [-bypassbitlocker] [-force] [-TaskRequest <FogTaskRequest>]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### byhost
```
Send-FogImage [-fogHost <Object>] [-StartAtTime <DateTime>] [-imageName <String>] [-debugMode] [-NoWol]
 [-shutdown] [-NoSnapins] [-bypassbitlocker] [-force] [-TaskRequest <FogTaskRequest>]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Starts or schedules a deploy task of the currently assigned image on a host

## EXAMPLES

### EXAMPLE 1
```
Deploy-FogImage -hostID "42"
```

Will queue a deploy task for host 42 right now

Note: under the mocked test harness this returns null because the active-tasks
fixture is static and doesn't reflect the task just created moments earlier in
the same call; against a real Fog server this returns the newly queued task.

Expected output:
null

### EXAMPLE 2
```
Push-FogImage -hostID "1234" -StartAtTime (Get-date 8pm)
```

Using the alias name for this command, Will schedule a deploy task for the host of id 1234 at 8pm the same day

### EXAMPLE 3
```
Send-FogImage -hostID "1234" -startAtTime ((Get-Date 8pm).adddays(2)).ToDateTime($null)
```

Using another alias for this command, will schedule a deploy  task for the host 1234 at 8pm 2 days from now.
i.e.
if today was friday, this would schedule it for sunday at 8pm.

### EXAMPLE 4
```
Send-FogImage -fogHost (Get-FogHost -hostname "comp-name") -imageName "Windows 10"
```

Will find the host by name "comp-name" and send the the image right now.

### EXAMPLE 5
```
Get-foghost -hostname "comp-name" | Send-FogImage -startAtTime (Get-Date 8pm) -debugMode
```

Will get the foghost object of name 'comp-name' and pipe it into the command.
It will queue a debug deploy task for the host at 8pm the same day.

## PARAMETERS

### -hostId
the hostid to start the deploy task for

```yaml
Type: Object
Parameter Sets: byId
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -fogHost
fogHost object (get-foghost) that can be brought in from pipeline

```yaml
Type: Object
Parameter Sets: byhost
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: True (ByValue)
Accept wildcard characters: False
```

### -StartAtTime
The time to start the deploy task, use Get-date to create the required datetime object
i.e.
(get-date 8pm) for 8pm today or (get-date 2am).adddays(1) for 2am tomorrow.

```yaml
Type: DateTime
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -imageName
The name of the image to deploy, uses currently set image if not specified
Tab completion of your fog server's image names if you're on pwsh 7+

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -debugMode
Switch param to mark the task as a debug task.
Will switch to an immediate task if a start time is specified.
Debug mode is only available for immediate tasks, it will not work with scheduled tasks.

```yaml
Type: SwitchParameter
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -NoWol
Switch param to not use wake on lan in the task, default is to use wake on lan

```yaml
Type: SwitchParameter
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -shutdown
Switch param to indicate the host should shutdown at the end of the task instead of restarting.

```yaml
Type: SwitchParameter
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -NoSnapins
Switch param for when running a scheduled task, you can choose to set deploysnapins to false so the
assigned snapins aren't auto scheduled too.
Only works in FOG 1.6+ and only with scheduled tasks.
If you specify this switch without a startattime it will automatically set the start time to 5 seconds from now.

```yaml
Type: SwitchParameter
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -bypassbitlocker
Switch param to bypass bitlocker checks, this will set the bitlocker flag to 1 in the task, this is the 'other5' property.

```yaml
Type: SwitchParameter
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -force
Switch param to force the removal of existing tasks for this host before creating a new task.
If you do not use this switch and a task already exists, the existing task will be returned instead of creating a new one.
Will search for both active tasks and scheduled tasks, if either exist, it will not create a new task unless you use this switch.

```yaml
Type: SwitchParameter
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -TaskRequest
A task request body, from New-FogTaskRequest or as a hashtable, used as the
base for the task this queues.
Any field it sets wins over the switches
below; anything it leaves unset keeps this cmdlet's own default.
An escape
hatch for a field this cmdlet does not expose, such as -sessionjoin.

```yaml
Type: FogTaskRequest
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -ProgressAction
{{ Fill ProgressAction Description }}

```yaml
Type: ActionPreference
Parameter Sets: (All)
Aliases: proga

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### CommonParameters
This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable, -InformationAction, -InformationVariable, -OutVariable, -OutBuffer, -PipelineVariable, -Verbose, -WarningAction, and -WarningVariable. For more information, see [about_CommonParameters](http://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES
The verbs used in the main name and alias names are meant to provide better usability as someone may search for approved powershell verbs 
when looking for this functionality or may simply look for deploy as that is the name of the task in fog.
It just happens to be an approved powershell verb too

## RELATED LINKS
