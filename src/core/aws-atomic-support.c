/***************************************************************************
 *                             Ada Web Server                              *
 *                                                                         *
 *                    Copyright (C) 2026, AdaCore                         *
 *                                                                         *
 * This library is free software;  you can redistribute it and/or modify   *
 * it under terms of the  GNU General Public License  as published by the  *
 * Free Software  Foundation;  either version 3,  or (at your  option) any *
 * later version. This library is distributed in the hope that it will be  *
 * useful, but WITHOUT ANY WARRANTY;  without even the implied warranty of *
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.                    *
 *                                                                         *
 * As a special exception under Section 7 of GPL version 3, you are        *
 * granted additional permissions described in the GCC Runtime Library     *
 * Exception, version 3.1, as published by the Free Software Foundation.   *
 *                                                                         *
 * You should have received a copy of the GNU General Public License and   *
 * a copy of the GCC Runtime Library Exception along with this program;    *
 * see the files COPYING3 and COPYING.RUNTIME respectively.  If not, see   *
 * <http://www.gnu.org/licenses/>.                                         *
 ***************************************************************************/

/* Support for the atomic operations used by AWS.Atomic.  This provides the
   compare-and-swap operation on access types for which the compiler has no
   intrinsic (it replaces the gnatcoll_sync_bool_compare_and_swap_access()
   helper that was provided by the GNATCOLL library). */

int
__aws_gnatcoll_sync_bool_compare_and_swap_access
    (void** ptr, void* oldval, void* newval)
{
      return __sync_bool_compare_and_swap (ptr, oldval, newval);
}
