#zerombr
#clearpart --all --initlabel --disklabel=gpt

part /boot/efi --fstype=efi      --asprimary --onpart=sda1 --size=99
part /boot     --fstype=xfs      --label=boot --onpart=sda2  --size=1000
part prepboot  --fstype=biosboot --asprimary --onpart=sda3 --size=4
part biosboot  --fstype=biosboot --asprimary --onpart=sda4 --size=1
part /         --size=10000 --fstype="xfs"   --mkfsoptions "-m bigtime=0,inobtcount=0" --grow --onpart=sda5

%pre
# Livemedia creator aarch64 VMs use /dev/vda, other arches seem to use /dev/sda:
export DISK=sda
if [[ "$(uname -m)" == "aarch64" ]]; then
  export DISK=vda
fi

# Clear the Master Boot Record
dd if=/dev/zero of=/dev/${DISK} bs=512 count=1
# Create a new GPT partition table
parted /dev/${DISK} mklabel gpt
# Create a partition for /boot/efi
parted /dev/${DISK} mkpart primary fat32 1MiB 100MiB
parted /dev/${DISK} set 1 boot on
# Create a partition for /boot
parted /dev/${DISK} mkpart primary xfs 100MiB 1100MiB
# Create a partition for prep
parted /dev/${DISK} mkpart primary 1100MiB 1104MiB
# Create a partition for bios_grub
parted /dev/${DISK} mkpart primary 1104MiB 1105MiB
# Create base XFS partition
parted /dev/${DISK} mkpart primary xfs 1106MiB 100%
%end


