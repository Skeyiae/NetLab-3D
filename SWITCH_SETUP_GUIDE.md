# Switch Configuration & Testing Guide
**Complete guide for testing Switch features in MikroTik Simulation**

---

## 📋 Table of Contents
1. [Basic Switch Configuration](#1-basic-switch-configuration)
2. [Single VLAN Configuration (Access Mode)](#2-single-vlan-configuration-access-mode)
3. [Multiple VLAN Configuration](#3-multiple-vlan-configuration)
4. [Trunk Port Configuration](#4-trunk-port-configuration)
5. [Inter-VLAN Routing with Router](#5-inter-vlan-routing-with-router)
6. [Testing & Verification](#6-testing--verification)
7. [CLI Commands Reference](#7-cli-commands-reference)
8. [Troubleshooting](#8-troubleshooting)

---

## 1. Basic Switch Configuration

### Topology Setup
```
PC1 ---- Fast0 [Switch] Fast1 ---- PC2
```

### Step 1: Place Devices
1. Click **Switch** button in navbar
2. Place 1 Switch in the workspace
3. Click **PC** button
4. Place 2 PCs (PC1 and PC2)

### Step 2: Connect Devices
1. Click **Straight Cable** button
2. Connect PC1 → Switch (will auto-assign to Fast0)
3. Connect PC2 → Switch (will auto-assign to Fast1)

### Step 3: Configure Switch
1. Click on Switch to open ConfigPanel
2. Set **Device Name**: `Switch1`
3. All ports are in **VLAN 1 (default)** by default
4. Click **Fast0** in sidebar → verify mode is **Access**, status is **Up**
5. Click **Fast1** in sidebar → verify mode is **Access**, status is **Up**

### Step 4: Configure PCs
**PC1:**
- IP Address: `192.168.1.10`
- Subnet Mask: `255.255.255.0`
- Gateway: `192.168.1.1`

**PC2:**
- IP Address: `192.168.1.20`
- Subnet Mask: `255.255.255.0`
- Gateway: `192.168.1.1`

### Step 5: Test Connectivity
1. Open PC1 CLI
2. Run: `ping 192.168.1.20`
3. **Expected**: Success! (Both PCs in same VLAN 1)

---

## 2. Single VLAN Configuration (Access Mode)

### Topology Setup
```
PC1 ---- Fast0 [Switch] Fast1 ---- PC2
PC3 ---- Fast2            Fast3 ---- PC4
```

### Scenario: Create VLAN 10 for Sales Department

### Step 1: Add VLAN
1. Open Switch ConfigPanel
2. In **AddVlan** section:
   - VLAN ID: `10`
   - VLAN Name: `Sales`
3. Click **AddVlan** button
4. VLAN 10 created! ✅

### Step 2: Assign Ports to VLAN 10
**Configure Fast0 (PC1):**
1. Click **Fast0** in sidebar
2. Mode: **Access** (already selected)
3. Status: **Up**
4. Click **Dropdown** next to VLAN ID
5. Select **VLAN 10 (Sales)**
6. Click **Save & Apply**

**Configure Fast1 (PC2):**
1. Click **Fast1** in sidebar
2. Mode: **Access**
3. Status: **Up**
4. Select **VLAN 10 (Sales)** from dropdown
5. Click **Save & Apply**

**Keep Fast2 and Fast3 in VLAN 1 (default)**

### Step 3: Configure IPs
**PC1 (VLAN 10):**
- IP: `10.10.10.1`
- Subnet: `255.255.255.0`

**PC2 (VLAN 10):**
- IP: `10.10.10.2`
- Subnet: `255.255.255.0`

**PC3 (VLAN 1):**
- IP: `192.168.1.10`
- Subnet: `255.255.255.0`

**PC4 (VLAN 1):**
- IP: `192.168.1.20`
- Subnet: `255.255.255.0`

### Step 4: Test Connectivity
**PC1 → PC2 (Same VLAN 10):**
```
ping 10.10.10.2
```
**Expected**: ✅ Success

**PC1 → PC3 (Different VLAN):**
```
ping 192.168.1.10
```
**Expected**: ❌ Failed (Different VLANs cannot communicate without router)

**PC3 → PC4 (Same VLAN 1):**
```
ping 192.168.1.20
```
**Expected**: ✅ Success

---

## 3. Multiple VLAN Configuration

### Topology Setup
```
PC1 (Sales)     ---- Fast0
PC2 (Sales)     ---- Fast1
PC3 (Marketing) ---- Fast2    [Switch]
PC4 (Marketing) ---- Fast3
PC5 (IT)        ---- Fast4
PC6 (IT)        ---- Fast5
```

### Step 1: Create Multiple VLANs
1. Open Switch ConfigPanel
2. Add VLANs:
   - VLAN 10: `Sales`
   - VLAN 20: `Marketing`
   - VLAN 30: `IT`

### Step 2: Assign Ports
| Port  | Device | VLAN | IP Address    |
|-------|--------|------|---------------|
| Fast0 | PC1    | 10   | 10.10.10.1    |
| Fast1 | PC2    | 10   | 10.10.10.2    |
| Fast2 | PC3    | 20   | 10.20.20.1    |
| Fast3 | PC4    | 20   | 10.20.20.2    |
| Fast4 | PC5    | 30   | 10.30.30.1    |
| Fast5 | PC6    | 30   | 10.30.30.2    |

**For each port:**
1. Click port in sidebar (e.g., Fast0)
2. Select VLAN from dropdown
3. Click **Save & Apply**

### Step 3: Verify Configuration
1. Click **CLI** tab
2. Run: `show vlan brief`

**Expected output:**
```
VLAN Name                             Status    Ports
---- -------------------------------- --------- -------------------------------
1    default                          active    
10   Sales                            active    Fast0, Fast1
20   Marketing                        active    Fast2, Fast3
30   IT                               active    Fast4, Fast5
```

### Step 4: Test Intra-VLAN Connectivity
**Within VLAN 10 (Sales):**
- PC1 → PC2: ✅ Success

**Within VLAN 20 (Marketing):**
- PC3 → PC4: ✅ Success

**Within VLAN 30 (IT):**
- PC5 → PC6: ✅ Success

**Between VLANs:**
- PC1 → PC3: ❌ Failed
- PC1 → PC5: ❌ Failed
- PC3 → PC5: ❌ Failed

---

## 4. Trunk Port Configuration

### Topology Setup
```
PC1 ---- Fast0 [Switch1] Fast14 ========= Fast0 [Switch2] Fast1 ---- PC2
(VLAN 10)                (TRUNK)         (TRUNK)                    (VLAN 10)

PC3 ---- Fast1 [Switch1]                        [Switch2] Fast2 ---- PC4
(VLAN 20)                                                           (VLAN 20)
```

### Scenario: Connect Two Switches with Trunk

### Step 1: Create VLANs on BOTH Switches
**On Switch1 and Switch2:**
1. Add VLAN 10: `Sales`
2. Add VLAN 20: `Marketing`

### Step 2: Configure Access Ports
**Switch1:**
- Fast0 → VLAN 10 (Access mode)
- Fast1 → VLAN 20 (Access mode)

**Switch2:**
- Fast1 → VLAN 10 (Access mode)
- Fast2 → VLAN 20 (Access mode)

### Step 3: Configure Trunk Ports
**Switch1 Fast14:**
1. Click **Fast14**
2. Mode: Select **Trunk**
3. Status: **Up**
4. Click **Save & Apply**

**Switch2 Fast0:**
1. Click **Fast0**
2. Mode: Select **Trunk**
3. Status: **Up**
4. Click **Save & Apply**

### Step 4: Connect Switches
1. Click **Straight Cable** (or Crossover, both work for trunk)
2. Connect Switch1 Fast14 → Switch2 Fast0

### Step 5: Configure PCs
| Device | Switch  | Port  | VLAN | IP Address    |
|--------|---------|-------|------|---------------|
| PC1    | Switch1 | Fast0 | 10   | 10.10.10.1    |
| PC2    | Switch2 | Fast1 | 10   | 10.10.10.2    |
| PC3    | Switch1 | Fast1 | 20   | 10.20.20.1    |
| PC4    | Switch2 | Fast2 | 20   | 10.20.20.2    |

### Step 6: Test Cross-Switch Connectivity
**VLAN 10 across switches:**
```
PC1 → ping 10.10.10.2 (PC2)
```
**Expected**: ✅ Success (Same VLAN, through trunk)

**VLAN 20 across switches:**
```
PC3 → ping 10.20.20.2 (PC4)
```
**Expected**: ✅ Success (Same VLAN, through trunk)

**Different VLANs:**
```
PC1 → ping 10.20.20.1 (PC3)
```
**Expected**: ❌ Failed (Different VLANs)

### Step 7: Verify Trunk Status
**On Switch1 CLI:**
```
show interfaces status
```
Look for Fast14 → Type should show **trunk**

---

## 5. Inter-VLAN Routing with Router

### Topology Setup
```
PC1 ---- Fast0 [Switch] Fast14 ---- Giga0 [Router]
(VLAN 10)

PC2 ---- Fast1 [Switch]
(VLAN 20)
```

### Scenario: Allow VLANs to communicate via Router

### Step 1: Create VLANs
**On Switch:**
- VLAN 10: `Sales`
- VLAN 20: `Marketing`

### Step 2: Configure Switch Ports
- Fast0 → VLAN 10 (Access)
- Fast1 → VLAN 20 (Access)
- Fast14 → **Trunk** mode (connected to router)

### Step 3: Configure Router Subinterfaces
**Router CLI:**
```
enable
configure terminal

! Subinterface for VLAN 10
interface GigabitEthernet0/0.10
encapsulation dot1Q 10
ip address 10.10.10.1 255.255.255.0
no shutdown
exit

! Subinterface for VLAN 20
interface GigabitEthernet0/0.20
encapsulation dot1Q 20
ip address 10.20.20.1 255.255.255.0
no shutdown
exit

! Enable main interface
interface GigabitEthernet0/0
no shutdown
exit
```

### Step 4: Configure PCs
**PC1 (VLAN 10):**
- IP: `10.10.10.10`
- Subnet: `255.255.255.0`
- Gateway: `10.10.10.1` (Router subinterface)

**PC2 (VLAN 20):**
- IP: `10.20.20.10`
- Subnet: `255.255.255.0`
- Gateway: `10.20.20.1` (Router subinterface)

### Step 5: Test Inter-VLAN Routing
**PC1 → PC2:**
```
ping 10.20.20.10
```
**Expected**: ✅ Success (Routed through router subinterfaces)

---

## 6. Testing & Verification

### Test Checklist

#### ✅ Basic Switch Functions
- [ ] Place switch successfully
- [ ] Connect devices with cables
- [ ] Open switch ConfigPanel
- [ ] Switch between Fast0-Fast14 ports
- [ ] Switch between Config and CLI tabs

#### ✅ VLAN Management
- [ ] Add new VLAN via GUI (AddVlan section)
- [ ] Add new VLAN via CLI (`vlan 10`, `name Sales`)
- [ ] View all VLANs (`show vlan brief`)
- [ ] Delete VLAN (via CLI: `no vlan 10`)

#### ✅ Port Configuration
- [ ] Change port to Access mode
- [ ] Change port to Trunk mode
- [ ] Assign VLAN to access port
- [ ] Shutdown port (status becomes disabled)
- [ ] Enable port (bring up)
- [ ] Save & Apply configuration

#### ✅ VLAN Dropdown
- [ ] Click dropdown button (arrow in VlanID textbox)
- [ ] Dropdown appears directly below VlanID
- [ ] Select VLAN from dropdown
- [ ] VlanID textbox updates with selection
- [ ] Dropdown closes after selection

#### ✅ Status Link (Port Table)
- [ ] View port status table (scrollable)
- [ ] See all 15 ports (Fast0-Fast14)
- [ ] Correct VLAN assignments shown
- [ ] Correct port types (access/trunk)
- [ ] MAC addresses learned (after traffic)

#### ✅ Connectivity Tests
- [ ] Same VLAN, same switch: Ping works
- [ ] Different VLAN, same switch: Ping fails (without router)
- [ ] Same VLAN, different switch (via trunk): Ping works
- [ ] Inter-VLAN via router: Ping works

#### ✅ CLI Commands
- [ ] `show vlan brief` - Shows VLAN table
- [ ] `show interfaces status` - Shows port status
- [ ] `show mac-address-table` - Shows learned MACs
- [ ] `show running-config` - Shows full config

---

## 7. CLI Commands Reference

### VLAN Commands
```
# Create VLAN
vlan 10
name Sales
exit

# View VLANs
show vlan
show vlan brief

# Delete VLAN
no vlan 10
```

### Interface Commands
```
# Configure access port
interface FastEthernet0/0
switchport mode access
switchport access vlan 10
no shutdown
exit

# Configure trunk port
interface FastEthernet0/14
switchport mode trunk
no shutdown
exit

# Shutdown port
interface FastEthernet0/5
shutdown
exit

# View interface status
show interfaces status
show int status
```

### MAC Address Table
```
# View MAC address table
show mac-address-table
show mac address-table
```

### Configuration Commands
```
# View running config
show running-config
show run

# Save config (auto-saved in this simulation)
write memory
copy running-config startup-config
```

---

## 8. Troubleshooting

### Problem: PCs in same VLAN cannot ping

**Possible causes:**
1. ❌ Ports not assigned to same VLAN
   - **Fix**: Check `show vlan brief`, verify both ports in same VLAN

2. ❌ Port is shutdown
   - **Fix**: `show int status`, bring port up with `no shutdown`

3. ❌ IP addresses not in same subnet
   - **Fix**: Verify IP config on both PCs

4. ❌ Cable not connected properly
   - **Fix**: Check physical connections

---

### Problem: Trunk not passing VLANs

**Possible causes:**
1. ❌ Port not in trunk mode
   - **Fix**: `interface Fast0/14`, `switchport mode trunk`

2. ❌ VLANs not created on both switches
   - **Fix**: Create matching VLANs on both sides

3. ❌ Trunk port is shutdown
   - **Fix**: `no shutdown` on trunk interface

---

### Problem: Dropdown not appearing

**Possible causes:**
1. ❌ No VLANs created yet
   - **Fix**: Create at least one VLAN first

2. ❌ Clicking too fast (debounce protection)
   - **Fix**: Wait 300ms between clicks

3. ❌ UI not synced
   - **Fix**: Close and reopen ConfigPanel

---

### Problem: CLI history disappears

**Possible causes:**
1. ❌ This is now fixed! CLI history persists across close/open
   - If still happening, check console for errors

---

### Problem: Status Link not updating

**Possible causes:**
1. ❌ Not clicking "Save & Apply"
   - **Fix**: Always click Save & Apply after port changes

2. ❌ Viewing old interface tab
   - **Fix**: Switch to different port and back

---

## 🎯 Quick Test Scenario

### "Department Network" - 5 Minutes Test

**Setup:**
1. Place 1 Switch, 4 PCs
2. Create VLAN 10 (Sales) and VLAN 20 (Marketing)
3. Assign:
   - Fast0 (PC1) → VLAN 10, IP: 10.10.10.1
   - Fast1 (PC2) → VLAN 10, IP: 10.10.10.2
   - Fast2 (PC3) → VLAN 20, IP: 10.20.20.1
   - Fast3 (PC4) → VLAN 20, IP: 10.20.20.2

**Tests:**
1. PC1 → PC2: ✅ Should work (same VLAN)
2. PC3 → PC4: ✅ Should work (same VLAN)
3. PC1 → PC3: ❌ Should fail (different VLAN)

**Expected time:** 5 minutes
**Tests all:** VLAN creation, port assignment, access mode, connectivity

---

## 📚 Additional Resources

- **Router Setup Guide**: See `ROUTER_SETUP_GUIDE.md` for router configuration
- **Multi-Place Setup**: See `MULTI_PLACE_SETUP.md` for teleport system
- **Implementation Status**: See `IMPLEMENTATION_STATUS.md` for feature list

---

**Last Updated**: December 19, 2026
**Version**: 1.0
**Author**: SekolahIndonesia Development Team
