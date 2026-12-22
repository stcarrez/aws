--
--  Copyright (C) 2024, AdaCore
--
--  SPDX-License-Identifier: GPL-3.0-or-later WITH GCC-exception-3.1
--
--  Unix implementation of AWS.OS.Random based on /dev/urandom, following
--  the approach of GNATCOLL.OS.Random but using direct C calls instead of
--  the GNATCOLL.OS.FS package.
with GNAT.Task_Lock;

package body AWS.OS.Random is

   use type Interfaces.C.size_t;

   type File_Descriptor is new Interfaces.C.int;
   --  POSIX file descriptor

   type ssize_t is new Interfaces.C.long;
   --  Return type of the C read() function (POSIX ssize_t)

   Invalid_FD : constant File_Descriptor := -1;

   O_CLOEXEC : constant Interfaces.C.int := 8#2000000#;
   --  Open /dev/urandom without sharing the file descriptor with child
   --  processes (O_RDONLY is zero).

   function C_Open
     (Path : Interfaces.C.char_array; Flags : Interfaces.C.int)
      return File_Descriptor
      with Import => True, Convention => C, External_Name => "open";

   function C_Read
     (Fd : File_Descriptor; Buf : System.Address; Count : Interfaces.C.size_t)
      return ssize_t
      with Import => True, Convention => C, External_Name => "read";

   Urandom_FD : File_Descriptor := Invalid_FD;
   --  A file descriptor on "/dev/urandom". The file descriptor is shared by
   --  all Ada tasks.

   ------------------
   -- Random_Bytes --
   ------------------

   procedure Random_Bytes
      (Buffer : System.Address;
       Size   : Interfaces.C.size_t)
   is
      Read_Bytes : ssize_t;
   begin
      --  Safely open one non-inherited handle to /dev/urandom.
      if Urandom_FD = Invalid_FD then
         GNAT.Task_Lock.Lock;
         if Urandom_FD = Invalid_FD then
            Urandom_FD := C_Open
              (Interfaces.C.To_C ("/dev/urandom"), O_CLOEXEC);
         end if;
         GNAT.Task_Lock.Unlock;
      end if;

      if Urandom_FD = Invalid_FD then
         raise OS_Error with "cannot open /dev/urandom";
      end if;

      Read_Bytes := C_Read (Urandom_FD, Buffer, Size);
      if Read_Bytes /= ssize_t (Size) then
         raise OS_Error with "error while reading data from /dev/urandom";
      end if;
   end Random_Bytes;

end AWS.OS.Random;
