/* Answers the assistant's read of ro.bootmode with "normal".
 *
 * wlan_assistant takes another path in a recovery: it stops after the first of
 * the two handovers the WLAN chip waits for, so the chip never powers up. This
 * preload makes it do what it does in the phone's own system.
 *
 * Built with the NDK and installed as /system/lib64/libfakeboot.so; the
 * compiled library is committed next to it because the recovery build has no
 * NDK of its own. Taken from the Skyward recovery for the same device.
 */
#include <dlfcn.h>
#include <string.h>

typedef int (*get_t)(const char*, char*);

int __system_property_get(const char* name, char* value) {
    static get_t real;
    if (!real) real = (get_t)dlsym(RTLD_NEXT, "__system_property_get");
    int n = real(name, value);
    if (n > 0 && strcmp(name, "ro.bootmode") == 0) {
        strcpy(value, "normal");
        n = 6;
    }
    return n;
}
