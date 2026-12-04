/*
 * Intel ACPI Component Architecture
 * AML/ASL+ Disassembler version 20230628 (64-bit version)
 * Copyright (c) 2000 - 2023 Intel Corporation
 * 
 * Disassembling to symbolic ASL+ operators
 *
 * Disassembly of SSDT-dGPU-On-v6.aml, Fri Dec  4 01:19:52 2026
 *
 * Original Table Header:
 *     Signature        "SSDT"
 *     Length           0x00000A18 (2584)
 *     Revision         0x02
 *     Checksum         0x16
 *     OEM ID           "CORP"
 *     OEM Table ID     "DGPUON"
 *     OEM Revision     0x00000006 (6)
 *     Compiler ID      "INTL"
 *     Compiler Version 0x20230628 (539166248)
 */
DefinitionBlock ("", "SSDT", 2, "CORP", "DGPUON", 0x00000006)
{
    External (_SB_.GGIV, MethodObj)    // 1 Arguments
    External (_SB_.PC00.DSSV, FieldUnitObj)
    External (_SB_.PC00.PEG1, DeviceObj)
    External (_SB_.PC00.PEG1.CEDR, FieldUnitObj)
    External (_SB_.PC00.PEG1.CMDR, FieldUnitObj)
    External (_SB_.PC00.PEG1.D0ST, FieldUnitObj)
    External (_SB_.PC00.PEG1.D3HT, FieldUnitObj)
    External (_SB_.PC00.PEG1.L23D, MethodObj)    // 0 Arguments
    External (_SB_.PC00.PEG1.LASX, FieldUnitObj)
    External (_SB_.PC00.PEG1.LDIS, FieldUnitObj)
    External (_SB_.PC00.PEG1.PDSX, FieldUnitObj)
    External (_SB_.PC00.PEG1.PEGP, DeviceObj)
    External (_SB_.PC00.PEG1.PEGP._ON_, MethodObj)    // 0 Arguments
    External (_SB_.PC00.PEG1.PEGP._STA, MethodObj)    // 0 Arguments
    External (_SB_.PC00.PEG1.PEGP.DGPS, IntObj)
    External (_SB_.PC00.PEG1.PEGP.NVID, FieldUnitObj)
    External (_SB_.PC00.PEG1.PEGP.PWGD, FieldUnitObj)
    External (_SB_.PC00.PEG1.PEGP.SSSV, FieldUnitObj)
    External (_SB_.PC00.PEG1.PEGP.XOFF, MethodObj)    // 0 Arguments
    External (_SB_.PC00.PEG1.PEGP.XPS3, MethodObj)    // 0 Arguments
    External (_SB_.PC00.PEG1.PON_, MethodObj)    // 0 Arguments
    External (_SB_.PC00.PEG1.PSTA, MethodObj)    // 0 Arguments
    External (_SB_.PC00.PEG1.SCB0, FieldUnitObj)
    External (_SB_.PC00.PEG1.VDID, FieldUnitObj)
    External (_SB_.PC00.PEG1.XINI, MethodObj)    // 0 Arguments
    External (_SB_.PC00.PEG1.XPR3, MethodObj)    // 0 Arguments
    External (VMDE, FieldUnitObj)

    Scope (\_SB.PC00.PEG1)
    {
        Name (DLOG, Zero)
        Method (_PR3, 0, NotSerialized)  // _PR3: Power Resources for D3hot
        {
            If (_OSI ("Darwin"))
            {
                Return (Package (0x00){})
            }

            If (CondRefOf (\_SB.PC00.PEG1.XPR3))
            {
                Return (\_SB.PC00.PEG1.XPR3 ())
            }

            Return (Package (0x00){})
        }

        Method (WAKP, 1, NotSerialized)
        {
            Local0 = Zero
            If (CondRefOf (\_SB.PC00.PEG1.PSTA))
            {
                If ((\_SB.PC00.PEG1.PSTA () == One))
                {
                    Local0 |= 0x02
                    If ((Arg0 == 0x05))
                    {
                        If (CondRefOf (\_SB.PC00.PEG1.PON))
                        {
                            Local0 |= 0x04
                            \_SB.PC00.PEG1.PON ()
                        }
                    }
                }
                ElseIf (CondRefOf (\_SB.PC00.PEG1.PON))
                {
                    Local0 |= 0x04
                    \_SB.PC00.PEG1.PON ()
                }
            }

            If (CondRefOf (\_SB.PC00.PEG1.LDIS))
            {
                If ((\_SB.PC00.PEG1.LDIS == One))
                {
                    Local0 |= 0x20
                    \_SB.PC00.PEG1.LDIS = Zero
                    Sleep (0x14)
                }
            }

            If ((CondRefOf (\_SB.PC00.PEG1.LASX) && CondRefOf (\_SB.PC00.PEG1.L23D)))
            {
                If ((\_SB.PC00.PEG1.LASX == Zero))
                {
                    If (CondRefOf (\_SB.PC00.PEG1.SCB0))
                    {
                        \_SB.PC00.PEG1.SCB0 = One
                    }

                    \_SB.PC00.PEG1.L23D ()
                }
            }

            If (CondRefOf (\_SB.PC00.PEG1.D3HT))
            {
                \_SB.PC00.PEG1.D3HT = Zero
            }

            If (CondRefOf (\_SB.PC00.PEG1.D0ST))
            {
                \_SB.PC00.PEG1.D0ST = Zero
            }

            If (CondRefOf (\_SB.PC00.PEG1.CMDR))
            {
                \_SB.PC00.PEG1.CMDR = 0x07
            }

            If (CondRefOf (\_SB.PC00.PEG1.CEDR))
            {
                \_SB.PC00.PEG1.CEDR = One
            }

            If (CondRefOf (\_SB.PC00.PEG1.PEGP.NVID))
            {
                Local1 = Zero
                While (((\_SB.PC00.PEG1.PEGP.NVID != 0x10DE) && (Local1 < 0x64)))
                {
                    Sleep (One)
                    Local1++
                }

                If ((\_SB.PC00.PEG1.PEGP.NVID == 0x10DE))
                {
                    Local0 |= 0x0100
                    If ((CondRefOf (\_SB.PC00.PEG1.PEGP.SSSV) && CondRefOf (\_SB.PC00.DSSV)))
                    {
                        \_SB.PC00.PEG1.PEGP.SSSV = \_SB.PC00.DSSV /* External reference */
                    }
                }
            }

            Return (Local0)
        }

        Method (_INI, 0, NotSerialized)  // _INI: Initialize
        {
            If (_OSI ("Darwin"))
            {
                Local1 = One
                Local4 = Zero
                If (CondRefOf (\_SB.PC00.PEG1.XINI))
                {
                    If (CondRefOf (\_SB.PC00.PEG1.XPR3))
                    {
                        Local4 = One
                    }
                }

                If ((Local4 == Zero))
                {
                    Local1 |= 0x2000
                }

                Local4 = Zero
                If (CondRefOf (\_SB.PC00.PEG1.PEGP.XPS3))
                {
                    If (CondRefOf (\_SB.PC00.PEG1.PEGP.XOFF))
                    {
                        Local4 = One
                    }
                }

                If ((Local4 == Zero))
                {
                    Local1 |= 0x00040000
                }

                If (CondRefOf (\VMDE))
                {
                    If ((\VMDE == One))
                    {
                        Local1 |= 0x8000
                    }
                }

                If (CondRefOf (\_SB.PC00.PEG1.PEGP._STA))
                {
                    If ((\_SB.PC00.PEG1.PEGP._STA () == Zero))
                    {
                        Local1 |= 0x00010000
                    }
                }

                If (CondRefOf (\_SB.PC00.PEG1.VDID))
                {
                    If ((\_SB.PC00.PEG1.VDID != 0xFFFFFFFF))
                    {
                        Local1 |= 0x0200
                    }
                }

                Local0 = Zero
                While ((Local0 < 0x0A))
                {
                    Local3 = WAKP (Local0)
                    Local1 |= Local3
                    If ((Local3 & 0x0100))
                    {
                        If ((Local0 > Zero))
                        {
                            Local1 |= 0x1000
                        }

                        Break
                    }

                    If ((Local0 == Zero))
                    {
                        If (CondRefOf (\_SB.PC00.PEG1.PEGP._ON))
                        {
                            Local1 |= 0x4000
                            \_SB.PC00.PEG1.PEGP._ON ()
                        }
                    }

                    Sleep (0x64)
                    Local0++
                }

                If ((CondRefOf (\_SB.GGIV) && CondRefOf (\_SB.PC00.PEG1.PEGP.PWGD)))
                {
                    If ((\_SB.GGIV (\_SB.PC00.PEG1.PEGP.PWGD) != Zero))
                    {
                        Local1 |= 0x08
                    }
                }

                If (CondRefOf (\_SB.PC00.PEG1.PSTA))
                {
                    If ((\_SB.PC00.PEG1.PSTA () == One))
                    {
                        Local1 |= 0x10
                    }
                }

                If (CondRefOf (\_SB.PC00.PEG1.LASX))
                {
                    If ((\_SB.PC00.PEG1.LASX == One))
                    {
                        Local1 |= 0x40
                    }
                }

                If (CondRefOf (\_SB.PC00.PEG1.PDSX))
                {
                    If ((\_SB.PC00.PEG1.PDSX == One))
                    {
                        Local1 |= 0x80
                    }
                }

                If (CondRefOf (\_SB.PC00.PEG1.PEGP.DGPS))
                {
                    \_SB.PC00.PEG1.PEGP.DGPS = Zero
                }

                DLOG = Local1
            }

            If (CondRefOf (\_SB.PC00.PEG1.XINI))
            {
                \_SB.PC00.PEG1.XINI ()
            }
        }

        Device (DDBG)
        {
            Name (_HID, "DDBG0001")  // _HID: Hardware ID
            Method (_STA, 0, NotSerialized)  // _STA: Status
            {
                If (_OSI ("Darwin"))
                {
                    Return (0x0F)
                }

                Return (Zero)
            }

            Method (_UID, 0, NotSerialized)  // _UID: Unique ID
            {
                Return (DLOG) /* \_SB_.PC00.PEG1.DLOG */
            }
        }
    }

    Scope (\_SB.PC00.PEG1.PEGP)
    {
        Method (_PS3, 0, NotSerialized)  // _PS3: Power State 3
        {
            If (_OSI ("Darwin"))
            {
                \_SB.PC00.PEG1.DLOG |= 0x0400
                Return (Zero)
            }

            If (CondRefOf (\_SB.PC00.PEG1.PEGP.XPS3))
            {
                \_SB.PC00.PEG1.PEGP.XPS3 ()
            }

            Return
        }

        Method (_OFF, 0, Serialized)  // _OFF: Power Off
        {
            If (_OSI ("Darwin"))
            {
                \_SB.PC00.PEG1.DLOG |= 0x0800
                Return
            }

            If (CondRefOf (\_SB.PC00.PEG1.PEGP.XOFF))
            {
                \_SB.PC00.PEG1.PEGP.XOFF ()
            }

            Return
        }
    }
}

