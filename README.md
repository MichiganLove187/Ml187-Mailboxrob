ml187-MailboxRob
A FiveM script for QBCore framework that adds a mailbox robbery system.




Features
Customizable mailbox locations and models
Parcels with random loot rewards
Cooldown system to prevent farming
Customizable rewards and item chances
Police notification system
Minimum police requirement option
Detailed configuration options


Add the "parcel" item to your QBCore shared items

```
["parcel"] = {
        ["name"] = "parcel",
        ["label"] = "Parcel",
        ["weight"] = 50,
        ["type"] = "item",
        ["image"] = "parcel.png",
        ["unique"] = false,
        ["useable"] = true,
        ["shouldClose"] = true,
        ["combinable"] = nil,
        ["description"] = "Hmm whats in this Parcel?."
    },
```
Add parcel image to your inventory images folder

Restart your server