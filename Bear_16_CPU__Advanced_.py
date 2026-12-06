import os
import time

import Bear_16_CPU as BearCPU
import Software.BBPL_Compiler as BBPLComp
import Software.Bear_16_Assembler as BearAsm
import Software.ROMWrite as ROMWrite  # noqa: PLR0402

trueOptions = ["yes", "y", "ye", "c", "correct", "t", "true"]

def feature(message):
    print(f"You picked: {message}")
    if timed:
        time.sleep(2)
    os.system('cls' if os.name == 'nt' else 'clear')

print("Welcome to the Bear-16 CPU")
time_input = input("Should there be a pause between options [Y/N]: ")
if time_input.lower() in trueOptions:
    timed = True
else:
    timed = False

while True:
    print("""Select an option: 
    1) Use the Emulator
    2) Assemble a program
    3) Write the ROM
    4) Compile a BBPL program
    5) Compile a Bear program (WORK IN PROGRESS - UNUSABLE)
    """)
    option = input()
    match option:
        case "1":
            feature("Emulate")
            try:
                BearCPU.main()
            except KeyboardInterrupt:
                pass
        case "2":
            feature("Assemble")
            BearAsm.main()
        case "3":
            feature("ROMWrite")
            ROMWrite.main()
        
        case "4":
            feature("Compile BBPL")
            BBPLComp.main()
        case _:
            print("This is not an option. Closing...")
            if timed:
                time.sleep(2)
            os.system('cls' if os.name == 'nt' else 'clear')
            break
    print("Option finished!")
    if timed:
        time.sleep(2)
    os.system('cls' if os.name == 'nt' else 'clear')
print("Thank you for using the Bear-16 CPU!")