{...}:
{
    networking.hostName = "rex";
    # system.stateVersion = "blah";
    fileSystems."/media/4tbRaid" = {
        device = "/dev/md0";
        fsType = "ext4";
    };
}
