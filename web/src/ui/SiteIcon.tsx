import { useState } from "react";

type SiteIconProps = {
  url: string;
  /** Sample links point at sites that don't exist. */
  sample?: boolean;
};

/**
 * The linked site's own icon, or its first letter when it has none.
 * It comes straight from the site, so no icon service learns about the links.
 */
export default function SiteIcon({ url, sample = false }: SiteIconProps) {
  const [loaded, setLoaded] = useState(false);
  const site = URL.canParse(url) ? new URL(url) : null;
  const name = site?.hostname ?? url;
  return (
    <span className="site" aria-hidden="true">
      {!loaded && name.replace(/^www\./, "").slice(0, 1)}
      {site && !sample && (
        <img
          src={site.origin + "/favicon.ico"}
          alt=""
          hidden={!loaded}
          referrerPolicy="no-referrer"
          decoding="async"
          onLoad={(event) =>
            // Some sites answer with an empty pixel.
            setLoaded(event.currentTarget.naturalWidth > 1)
          }
        />
      )}
    </span>
  );
}
